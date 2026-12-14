/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

const fs = require('node:fs');
const path = require('node:path');
const { parse: parseScript } = require('@babel/parser');
const { Preprocessor } = require('content-tag');
const globby = require('globby');
const recast = require('ember-template-recast');
const transform = require('./index');

const HANDLER_NAME = 'hdsTextareaValueChange';
const GENERATED_HANDLER_PATTERN = new RegExp(`^(this\\.)?${HANDLER_NAME}\\d*$`);
const TEXTAREA_USAGE_PATTERN = /(?:textarea|key-value-inputs|masked-input|maskedinput)/i;

function walk(node, callback) {
  if (!node || typeof node !== 'object') return;
  if (Array.isArray(node)) {
    node.forEach((child) => walk(child, callback));
    return;
  }
  if (node.type) callback(node);
  for (const [key, value] of Object.entries(node)) {
    if (!['loc', 'tokens', 'comments'].includes(key)) walk(value, callback);
  }
}

function applyEdits(source, edits) {
  for (const { start, end, text } of edits.sort((a, b) => b.start - a.start)) {
    source = source.slice(0, start) + text + source.slice(end);
  }
  return source;
}

function formatSpecifier({ imported, local }) {
  return local === imported ? imported : `${imported} as ${local}`;
}

function staticMemberKey(member) {
  if (member.key?.type === 'Identifier' && !member.computed) return member.key.name;
  if (member.key?.type === 'StringLiteral') return member.key.value;
  return undefined;
}

function templatesIn(source, filename) {
  if (!/\.(gts|gjs)$/.test(filename)) return [];
  const processor = new Preprocessor();
  try {
    return processor.parse(source, { filename }).map((template) => {
      // content-tag reports UTF-8 byte offsets, whereas Babel and slice use UTF-16.
      const offset = (index) => Buffer.from(source).subarray(0, index).toString().length;
      return {
        ...template,
        range: { start: offset(template.range.start), end: offset(template.range.end) },
        contentRange: {
          start: offset(template.contentRange.start),
          end: offset(template.contentRange.end),
        },
      };
    });
  } finally {
    processor.free();
  }
}

function scriptState(source, filename) {
  const templates = templatesIn(source, filename);
  const masked = applyEdits(
    source,
    templates.map(({ range, type }) => {
      const blank = source.slice(range.start, range.end).replace(/[^\r\n]/g, ' ');
      return {
        ...range,
        text: type === 'expression' ? `null${blank.slice(4)}` : blank,
      };
    })
  );
  let ast;
  try {
    ast = parseScript(masked, {
      sourceType: 'module',
      plugins: [
        'decorators-legacy',
        ...(filename.endsWith('ts') ? ['typescript'] : []),
        'exportDefaultFrom',
        'importMeta',
        'decoratorAutoAccessors',
        'explicitResourceManagement',
        'importAttributes',
      ],
    });
  } catch (error) {
    throw new Error(`[v8/textarea] ${filename}: Failed to parse script: ${error.message}`, {
      cause: error,
    });
  }
  const imports = ast.program.body.filter((node) => node.type === 'ImportDeclaration');
  const onAliases = new Set(
    imports
      .filter((entry) => entry.source.value === '@ember/modifier' && entry.importKind !== 'type')
      .flatMap((entry) =>
        entry.specifiers
          .filter(
            (specifier) =>
              specifier.type === 'ImportSpecifier' &&
              specifier.imported.name === 'on' &&
              specifier.importKind !== 'type'
          )
          .map((specifier) => specifier.local.name)
      )
  );
  const additions = [];
  const edits = [];
  const owners = new Map();
  const components = new Map();
  const topLevelBindings = new Set();
  const localBindings = new Set();
  const recordBindings = (pattern, set) =>
    walk(pattern, (node) => {
      if (node.type === 'Identifier') set.add(node.name);
    });

  for (const node of ast.program.body) {
    if (node.type === 'ImportDeclaration') {
      node.specifiers.forEach((specifier) => topLevelBindings.add(specifier.local.name));
      continue;
    }
    const declaration = node.type.startsWith('Export') ? node.declaration : node;
    if (declaration?.type === 'VariableDeclaration') {
      declaration.declarations.forEach((decl) => recordBindings(decl.id, topLevelBindings));
    } else if (declaration?.id) {
      topLevelBindings.add(declaration.id.name);
    }
  }

  walk(ast, (node) => {
    if (node.type === 'VariableDeclarator') recordBindings(node.id, localBindings);
    if (node.type === 'CatchClause') recordBindings(node.param, localBindings);
    if (/Function|Method/.test(node.type)) {
      if (node.id) recordBindings(node.id, localBindings);
      recordBindings(node.params, localBindings);
    }
    if ((node.type === 'ClassDeclaration' || node.type === 'ClassExpression') && node.id) {
      recordBindings(node.id, localBindings);
    }
  });

  const freshMember = (owner, name) => {
    const members = owner.body?.body || owner.body || owner.properties || [];
    let candidate = name;
    for (
      let suffix = 2;
      topLevelBindings.has(candidate) ||
      (owner.type === 'Program' && localBindings.has(candidate)) ||
      members.some((m) => staticMemberKey(m) === candidate || m.id?.name === candidate);
      suffix++
    ) {
      candidate = `${name}${suffix}`;
    }
    topLevelBindings.add(candidate);
    return candidate;
  };

  const importName = (module, imported, reserved = new Set()) => {
    for (const entry of imports) {
      if (entry.source.value !== module || entry.importKind === 'type') continue;
      const specifier = entry.specifiers.find(
        (item) =>
          item.type === 'ImportSpecifier' &&
          item.imported.name === imported &&
          item.importKind !== 'type' &&
          !reserved.has(item.local.name) &&
          !localBindings.has(item.local.name)
      );
      if (specifier) return specifier.local.name;
    }
    const existing = additions.find((item) => item.module === module && item.imported === imported);
    if (existing) return existing.local;
    let local = imported;
    for (
      let suffix = 2;
      topLevelBindings.has(local) || localBindings.has(local) || reserved.has(local);
      suffix++
    ) {
      local = `${imported}${suffix}`;
    }
    topLevelBindings.add(local);
    additions.push({ module, imported, local });
    return local;
  };
  for (const entry of imports) {
    if (entry.importKind === 'type') continue;
    for (const specifier of entry.specifiers) {
      if (specifier.importKind === 'type') continue;
      const direct = entry.source.value.match(
        /^@hashicorp\/design-system-components\/components\/hds\/form\/(textarea\/(?:base|field)|masked-input\/(?:base|field)|key-value-inputs(?:\/(?:field|index))?)(?:\.js)?$/
      );
      const names = {
        HdsFormTextareaBase: 'textarea',
        HdsFormTextareaField: 'textarea',
        HdsFormMaskedInputBase: 'masked-input',
        HdsFormMaskedInputField: 'masked-input',
        HdsFormKeyValueInputs: 'collection',
        HdsFormKeyValueInputsField: 'field',
      };
      if (direct && specifier.type === 'ImportDefaultSpecifier') {
        let componentType = 'collection';
        if (direct[1].startsWith('textarea/')) componentType = 'textarea';
        else if (direct[1].startsWith('masked-input/')) componentType = 'masked-input';
        else if (direct[1].endsWith('/field')) componentType = 'field';
        components.set(specifier.local.name, componentType);
      } else if (
        entry.source.value === '@hashicorp/design-system-components/components' &&
        specifier.type === 'ImportSpecifier' &&
        names[specifier.imported.name]
      ) {
        components.set(specifier.local.name, names[specifier.imported.name]);
      }
    }
    for (const name of components.keys()) {
      if (localBindings.has(name)) {
        components.delete(name);
        console.warn(
          `[v8/textarea] ${filename}: Imported component "${name}" is shadowed in JavaScript. Review its templates manually; this alias was not migrated.`
        );
      }
    }
  }
  function defaultOwner() {
    let declaration = ast.program.body.find(
      (node) => node.type === 'ExportDefaultDeclaration'
    )?.declaration;
    if (declaration?.type === 'Identifier') {
      const name = declaration.name;
      declaration = undefined;
      for (const statement of ast.program.body) {
        const moduleDeclaration =
          statement.type === 'ExportNamedDeclaration' ? statement.declaration : statement;
        if (moduleDeclaration?.type === 'ClassDeclaration' && moduleDeclaration.id?.name === name) {
          declaration = moduleDeclaration;
          break;
        }
        if (moduleDeclaration?.type === 'VariableDeclaration') {
          const binding = moduleDeclaration.declarations.find(
            (item) => item.id.type === 'Identifier' && item.id.name === name
          );
          if (binding) {
            declaration = binding.init;
            break;
          }
        }
      }
    }
    if (['ClassDeclaration', 'ClassExpression'].includes(declaration?.type)) {
      return declaration.body;
    }
    if (
      declaration?.type === 'CallExpression' &&
      declaration.callee.type === 'MemberExpression' &&
      declaration.callee.property.name === 'extend'
    ) {
      return declaration.arguments.at(-1)?.type === 'ObjectExpression'
        ? declaration.arguments.at(-1)
        : null;
    }
    return null;
  }
  function ownerFor(template) {
    if (!template) return defaultOwner();
    if (template.type === 'expression') return ast.program;
    let owner;
    walk(ast, (node) => {
      if (
        node.type === 'ClassBody' &&
        node.start < template.range.start &&
        node.end > template.range.end &&
        (!owner || node.end - node.start < owner.end - owner.start)
      ) {
        owner = node;
      }
    });
    return owner;
  }
  function context(owner, strict) {
    if (owners.has(owner)) return owners.get(owner);
    const handler = freshMember(owner, HANDLER_NAME);
    let used = false;
    const on = strict ? importName('@ember/modifier', 'on') : 'on';
    const fn = strict ? importName('@ember/helper', 'fn') : 'fn';
    const reference = owner.type === 'Program' ? handler : `this.${handler}`;
    const result = {
      strict,
      components,
      onAliases: [...onAliases],
      on,
      fn,
      handler: reference,
      isMigrated(node) {
        // Existing generated handlers are retained on subsequent runs.
        const value = node.attributes.find((attribute) => attribute.name === '@value')?.value;
        return node.modifiers.some((modifier) => {
          const [name, callback] = modifier.params;
          if (
            modifier.path.original !== on ||
            name?.value !== 'input' ||
            callback?.type !== 'SubExpression' ||
            callback.path.original !== fn ||
            `${callback.params[1]?.original}.${callback.params[2]?.value}` !==
              value.path?.original ||
            !GENERATED_HANDLER_PATTERN.test(callback.params[0]?.original || '')
          ) {
            return false;
          }
          const handlerName = callback.params[0].original.replace(/^this\./, '');
          const members = owner.body || owner.properties;
          return members.some(
            (member) =>
              (member.key?.name === handlerName ||
                (member.type === 'VariableDeclaration' &&
                  member.declarations.some((item) => item.id.name === handlerName))) &&
              source.slice(member.start, member.end).includes('HTMLTextAreaElement')
          );
        });
      },
      register(object, property, node, report) {
        const members = (owner.body || owner.properties).filter((member) => !member.static);
        if (object === 'this.args') {
          report(
            node,
            `Component argument "this.args.${property}" is read-only. Pass an update action from the parent component instead.`
          );
          return false;
        }
        if (
          object === 'this' &&
          members.some((member) => staticMemberKey(member) === property && member.kind === 'get') &&
          !members.some((member) => staticMemberKey(member) === property && member.kind === 'set')
        ) {
          report(
            node,
            `Getter-only property "${property}" cannot be updated directly. Add a setter or custom event handler.`
          );
          return false;
        }
        if (
          object === 'this' &&
          members.some((member) => staticMemberKey(member) === property && member.readonly)
        ) {
          report(
            node,
            `Readonly property "${property}" cannot be updated directly. Add an explicit value-update handler.`
          );
          return false;
        }
        used = true;
        return true;
      },
      finish() {
        if (!used) return;
        const set = importName(
          '@ember/object',
          'set',
          new Set(['object', 'key', 'event', 'target'])
        );
        const typed = filename.endsWith('ts');
        const args = typed ? 'object: object, key: string, event: Event' : 'object, key, event';
        const body = `{
    const target = event.target;
    if (!(target instanceof HTMLTextAreaElement)) {
      throw new TypeError('Expected a textarea event target');
    }
    ${set}(object, key, target.value);
  }`;
        if (owner.type === 'Program') {
          const position = imports.at(-1)?.end || ast.program.interpreter?.end || 0;
          edits.push({
            start: position,
            end: position,
            text: `\nconst ${handler} = (${args}) => ${body};\n`,
          });
        } else if (owner.type === 'ObjectExpression') {
          const last = owner.properties.at(-1);
          const trailing = owner.extra?.trailingComma !== undefined;
          // Add the comma right after the last property so it doesn't land on its own line.
          if (last && !trailing) edits.push({ start: last.end, end: last.end, text: ',' });
          edits.push({
            start: owner.end - 1,
            end: owner.end - 1,
            text: `\n  ${handler}: ${importName('@ember/object', 'action')}(function (${args}) ${body}),\n`,
          });
        } else {
          edits.push({
            start: owner.end - 1,
            end: owner.end - 1,
            text: `\n  ${handler} = (${args}) => ${body};\n`,
          });
        }
      },
    };
    owners.set(owner, result);
    return result;
  }
  return {
    templates,
    edits,
    components,
    ownerFor,
    context,
    finish() {
      for (const entry of owners.values()) entry.finish();
      if (!edits.length) return source;
      // Only emit imports actually referenced by the migrated output.
      const output = applyEdits(source, [...edits]);
      const needed = additions.filter(({ local }) => {
        const count = output.match(new RegExp(`\\b${local}\\b`, 'g'))?.length || 0;
        const originalCount = source.match(new RegExp(`\\b${local}\\b`, 'g'))?.length || 0;
        return count > originalCount;
      });
      if (needed.length) {
        const byModule = new Map();
        for (const item of needed) {
          if (!byModule.has(item.module)) byModule.set(item.module, []);
          byModule.get(item.module).push(item);
        }

        const newImportDeclarations = [];

        for (const [module, items] of byModule.entries()) {
          const existingImport = imports.find(
            (entry) =>
              entry.source.value === module &&
              entry.importKind !== 'type' &&
              entry.specifiers.some((s) => s.type === 'ImportSpecifier')
          );
          if (existingImport) {
            const lastSpecifier = existingImport.specifiers
              .filter((s) => s.type === 'ImportSpecifier')
              .at(-1);
            const isMultiline = source
              .slice(existingImport.start, existingImport.end)
              .includes('\n');
            const indent = source.slice(0, lastSpecifier.start).split('\n').at(-1).match(/^\s*/)[0];
            const separator = isMultiline ? `,\n${indent}` : ', ';
            // Insert right after the last specifier so an existing trailing comma stays valid.
            edits.push({
              start: lastSpecifier.end,
              end: lastSpecifier.end,
              text: items.map((item) => `${separator}${formatSpecifier(item)}`).join(''),
            });
          } else {
            const specifiers = items.map(formatSpecifier).join(', ');
            newImportDeclarations.push(`import { ${specifiers} } from '${module}';`);
          }
        }

        if (newImportDeclarations.length) {
          const position = imports.at(-1)?.end || ast.program.interpreter?.end || 0;
          edits.push({
            start: position,
            end: position,
            text: `\n${newImportDeclarations.join('\n')}\n`,
          });
        }
      }
      return applyEdits(source, edits);
    },
  };
}

function backingFor(filename, read) {
  const withoutExtension = filename.slice(0, -4);
  const candidates = [`${withoutExtension}.js`, `${withoutExtension}.ts`];
  if (path.basename(filename) === 'template.hbs') {
    const directory = path.dirname(filename);
    candidates.push(path.join(directory, 'component.js'), path.join(directory, 'component.ts'));
    candidates.push(path.join(directory, 'controller.js'), path.join(directory, 'controller.ts'));
  }
  const segment = `${path.sep}templates${path.sep}`;
  if (filename.includes(segment)) {
    const [root, relative] = withoutExtension.split(segment);
    if (relative.startsWith(`components${path.sep}`)) {
      candidates.push(path.join(root, `${relative}.js`), path.join(root, `${relative}.ts`));
    } else {
      candidates.push(
        path.join(root, 'controllers', `${relative}.js`),
        path.join(root, 'controllers', `${relative}.ts`)
      );
    }
  }
  const existing = candidates.filter((candidate) => read(candidate) !== undefined);
  if (existing.length > 1) throw new Error(`Ambiguous backing files for ${filename}: ${existing}`);
  return existing[0];
}

function migrate(files, { helpers = false } = {}) {
  const sources = new Map(Object.entries(files));
  const states = new Map();
  const outputs = new Map();
  const read = (filename) => {
    if (!sources.has(filename) && fs.existsSync(filename)) {
      sources.set(filename, fs.readFileSync(filename, 'utf8'));
    }
    return sources.get(filename);
  };
  const stateFor = (filename) => {
    if (!states.has(filename)) states.set(filename, scriptState(read(filename), filename));
    return states.get(filename);
  };
  const migrateTemplate = (source, filename, backing, location) => {
    let ast;
    try {
      ast = recast.parse(source);
    } catch (error) {
      const templateLine = error.hash?.loc?.first_line ?? error.loc?.line ?? 1;
      const templateColumn = error.hash?.loc?.first_column ?? error.loc?.column ?? 0;
      const line = templateLine + (location?.line || 0);
      const col = templateColumn + 1 + (templateLine === 1 ? location?.column || 0 : 0);
      const msg = error.message.split('\n')[0];
      console.warn(
        `[v8/textarea] ${filename}:${line}:${col}: Could not parse template (${msg}); manual migration is required.`
      );
      return source;
    }
    return transform(
      { source, path: filename },
      {
        parse: () => ast,
        visit: (parsed, plugin) => recast.transform(parsed, plugin).code,
        backing,
        location,
      }
    );
  };
  const previous = process.env.CODEMOD_CLI_ARGS;
  process.env.CODEMOD_CLI_ARGS = JSON.stringify({ helpers });
  try {
    for (const [filename, source] of Object.entries(files)) {
      if (filename.endsWith('.hbs')) {
        if (!TEXTAREA_USAGE_PATTERN.test(source)) {
          continue;
        }
        const backingPath = backingFor(filename, read);
        const state = backingPath && stateFor(backingPath);
        const owner = state?.ownerFor();
        outputs.set(
          filename,
          migrateTemplate(source, filename, owner ? state.context(owner, false) : undefined)
        );
      } else if (/\.(gjs|gts)$/.test(filename)) {
        if (!TEXTAREA_USAGE_PATTERN.test(source)) {
          continue;
        }
        const state = stateFor(filename);
        for (const template of state.templates) {
          if (state.components.size === 0 && !TEXTAREA_USAGE_PATTERN.test(template.contents)) {
            continue;
          }
          const owner = state.ownerFor(template);
          if (!owner) throw new Error(`Cannot identify template owner in ${filename}`);
          const prefix = source.slice(0, template.contentRange.start).split('\n');
          const output = migrateTemplate(template.contents, filename, state.context(owner, true), {
            line: prefix.length - 1,
            column: prefix.at(-1).length,
          });
          if (output !== template.contents) {
            state.edits.push({ ...template.contentRange, text: output });
          }
        }
      }
    }
    for (const [filename, state] of states) outputs.set(filename, state.finish());
    return Object.fromEntries(
      [...outputs].filter(([filename, source]) => source !== read(filename))
    );
  } finally {
    if (previous === undefined) delete process.env.CODEMOD_CLI_ARGS;
    else process.env.CODEMOD_CLI_ARGS = previous;
  }
}

async function run(args) {
  const flags = new Set(args.filter((argument) => argument.startsWith('--')));
  for (const flag of flags) {
    if (!['--dry', '--print', '--helpers'].includes(flag)) {
      throw new Error(`Unsupported v8/textarea option: ${flag}`);
    }
  }
  const patterns = args.filter((argument) => !argument.startsWith('--'));
  if (!patterns.length) throw new Error('Provide paths or globs for .hbs, .gjs, and .gts files.');
  const filenames = await globby(patterns, {
    absolute: true,
    ignore: ['**/node_modules/**', '**/dist/**', '**/tmp/**'],
  });
  if (!filenames.length) throw new Error('No files matched the supplied paths or globs.');
  if (!filenames.some((filename) => /\.(hbs|gjs|gts)$/.test(filename))) {
    throw new Error('Include .hbs, .gjs, or .gts files in the migration paths.');
  }
  const files = Object.fromEntries(
    filenames.map((filename) => [filename, fs.readFileSync(filename, 'utf8')])
  );
  // Plan every paired edit before writing, so parse errors cannot leave half a migration.
  const changes = migrate(files, { helpers: flags.has('--helpers') });
  for (const [filename, source] of Object.entries(changes)) {
    if (flags.has('--print')) console.log(`--- ${filename}\n${source}`);
    if (!flags.has('--dry')) fs.writeFileSync(filename, source);
  }
  console.log(
    `[v8/textarea] ${flags.has('--dry') ? 'Would update' : 'Updated'} ${Object.keys(changes).length} files.`
  );
}

module.exports = { migrate, run };
