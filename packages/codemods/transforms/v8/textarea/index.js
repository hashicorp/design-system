/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

const fs = require('node:fs');
const path = require('node:path');
const { getOptions } = require('codemod-cli');

function hasHelpers(filePath) {
  let directory = path.dirname(path.resolve(filePath));
  while (true) {
    const manifest = path.join(directory, 'package.json');
    if (fs.existsSync(manifest)) {
      const { dependencies, devDependencies } = JSON.parse(fs.readFileSync(manifest, 'utf8'));
      const packages = { ...dependencies, ...devDependencies };
      return Boolean(
        packages['ember-set-helper'] &&
          (packages['@nullvoxpopuli/ember-composable-helpers'] ||
            packages['ember-composable-helpers'])
      );
    }
    const parent = path.dirname(directory);
    if (parent === directory) return false;
    directory = parent;
  }
}

const READONLY_OR_DISABLED_ATTRIBUTES = ['readonly', 'disabled'];

function isTruthyAttribute(attr) {
  if (attr.value.type === 'TextNode') return attr.value.chars !== 'false';
  if (attr.value.type === 'MustacheStatement') {
    return attr.value.path.type === 'BooleanLiteral' && attr.value.path.value === true;
  }
  return false;
}

function isReadOnlyOrDisabled(node) {
  return node.attributes.some(
    (attr) => READONLY_OR_DISABLED_ATTRIBUTES.includes(attr.name) && isTruthyAttribute(attr)
  );
}

function canRenderMultiline(node) {
  const attribute = node.attributes.find((attr) => attr.name === '@isMultiline');
  if (!attribute) return false;
  return !(
    attribute.value?.type === 'MustacheStatement' &&
    attribute.value.path.type === 'BooleanLiteral' &&
    attribute.value.path.value === false
  );
}

function isGeneratedHandler(modifier, value) {
  const [eventName, callback] = modifier.params;
  return (
    modifier.path.original === 'on' &&
    eventName?.value === 'input' &&
    callback?.type === 'SubExpression' &&
    callback.path.original === 'pick' &&
    callback.params[0]?.value === 'target.value' &&
    callback.params[1]?.type === 'SubExpression' &&
    callback.params[1].path.original === 'set' &&
    callback.params[1].params.length === 2 &&
    `${callback.params[1].params[0].original}.${callback.params[1].params[1].value}` ===
      value.path?.original
  );
}

function hasOnHandler(node, eventName, onAliases = []) {
  return node.modifiers.some(
    (modifier) =>
      (modifier.path.original === 'on' || onAliases.includes(modifier.path.original)) &&
      modifier.params[0]?.value === eventName
  );
}

function describeValue(value) {
  // Literals such as `{{true}}` or `{{1}}` have a non-string `original`, so only
  // describe string paths.
  if (value.type !== 'MustacheStatement' || typeof value.path.original !== 'string') {
    return '@value expression';
  }
  const { original } = value.path;
  if (value.params.length || value.hash.pairs.length) {
    return `helper invocation "${original}"`;
  }
  if (original.startsWith('@') && !original.includes('.')) {
    return `standalone argument "${original}"`;
  }
  return `expression "${original}"`;
}

module.exports = function ({ source, path: filePath }, { parse, visit, backing, location }) {
  const ast = parse(source);
  const options = getOptions();
  const helpersAvailable = options.helpers === true || hasHelpers(filePath);
  const scopes = [];
  const elements = [];

  return visit(ast, (env) => {
    const { builders: b } = env.syntax;
    const report = (node, message) => {
      console.warn(
        `[v8/textarea] ${filePath}:${node.loc.start.line + (location?.line || 0)}:${node.loc.start.column + 1 + (node.loc.start.line === 1 ? location?.column || 0 : 0)}: ${message}`
      );
    };
    const pushScope = (blockParams, type = null) => {
      scopes.push(new Map(blockParams.map((name, index) => [name, index === 0 ? type : null])));
    };
    const contextualType = (tag) => {
      const [name, member, ...rest] = tag.split('.');
      if (rest.length) return null;
      for (let index = scopes.length - 1; index >= 0; index--) {
        if (scopes[index].has(name)) {
          const type = scopes[index].get(name);
          if (type === 'row' && member === 'Field') return 'field';
          if (type === 'field' && member === 'Textarea') return 'textarea';
          if (type === 'field' && member === 'MaskedInput') return 'masked-input';
          return null;
        }
      }
      return null;
    };

    return {
      Block: {
        enter(node) {
          pushScope(node.blockParams);
        },
        exit() {
          scopes.pop();
        },
      },
      ElementNode: {
        enter(node) {
          let type = contextualType(node.tag);
          if (node.tag === 'Hds::Form::KeyValueInputs') type = 'collection';
          if (node.tag === 'Hds::Form::KeyValueInputs::Field') type = 'field';
          const shadowed = scopes.some((scope) => scope.has(node.tag.split('.')[0]));
          if (backing?.components.has(node.tag) && !shadowed) {
            type = backing.components.get(node.tag);
          }
          if (node.tag === ':row' && elements[elements.length - 1] === 'collection') type = 'row';
          const isTextarea =
            ['Hds::Form::Textarea::Base', 'Hds::Form::Textarea::Field'].includes(node.tag) ||
            type === 'textarea';
          const isMaskedInput =
            ['Hds::Form::MaskedInput::Base', 'Hds::Form::MaskedInput::Field'].includes(node.tag) ||
            type === 'masked-input';
          pushScope(node.blockParams, type);
          elements.push(type);
          if (isMaskedInput) {
            if (canRenderMultiline(node)) {
              report(
                node,
                'Multiline MaskedInput renders a textarea. Add an explicit input handler to update @value, and review selectors for removed textarea classes; no handlers were added.'
              );
            }
            return;
          }
          if (!isTextarea) return;

          const value = node.attributes.find((attribute) => attribute.name === '@value')?.value;
          if (!value || value.type === 'TextNode') return;
          if (
            value.type === 'MustacheStatement' &&
            ['StringLiteral', 'UndefinedLiteral', 'NullLiteral'].includes(value.path.type)
          ) {
            return;
          }

          const hasForwardedAttributes = node.attributes.some(
            (attribute) => attribute.name === '...attributes'
          );
          // Forwarded attributes can override static readonly and disabled attributes.
          if (!hasForwardedAttributes && isReadOnlyOrDisabled(node)) return;
          // Skip textareas that already have the single `input` handler this codemod generates.
          if (
            node.modifiers.length === 1 &&
            !hasForwardedAttributes &&
            isGeneratedHandler(node.modifiers[0], value)
          ) {
            return;
          }
          if (backing && backing.isMigrated(node)) return;
          // Existing handlers, modifiers and forwarded attributes are never rewritten.
          // Report them for manual review instead of risking a duplicate or conflicting handler.
          if (hasForwardedAttributes) {
            report(
              node,
              'Review forwarded attributes (...attributes). Ensure input handlers explicitly update @value; no handlers were added.'
            );
            return;
          }
          if (
            node.attributes.some((attribute) =>
              ['oninput', 'onchange'].includes(attribute.name.toLowerCase())
            )
          ) {
            report(
              node,
              'Existing input or change handler attribute found; verify it explicitly updates state; no handlers were added.'
            );
            return;
          }
          const mayHandleInputOrChange = node.modifiers.some((modifier) => {
            const name = modifier.path.original;
            if (name === 'on' || backing?.onAliases.includes(name)) {
              return modifier.params[0]?.type !== 'StringLiteral';
            }
            if (name !== 'action' || backing?.strict) return false;

            const event = modifier.hash.pairs.find(({ key }) => key === 'on')?.value;
            if (!event) return false;
            return event.type !== 'StringLiteral' || ['input', 'change'].includes(event.value);
          });
          if (mayHandleInputOrChange) {
            report(
              node,
              'An existing modifier may handle input or change. Verify it explicitly updates state; no handlers were added.'
            );
            return;
          }
          if (hasOnHandler(node, 'input', backing?.onAliases)) {
            report(
              node,
              'Existing input handler found; verify it explicitly updates state; no handlers were added.'
            );
            return;
          }
          if (hasOnHandler(node, 'change', backing?.onAliases)) {
            report(
              node,
              'Only a change handler was found; state will update on blur rather than keystroke. Add an input handler if immediate state updates are required; no handlers were added.'
            );
            return;
          }
          if (!backing && node.modifiers.length) {
            report(
              node,
              'Review existing modifiers. Ensure input handlers explicitly update @value; no handlers were added.'
            );
            return;
          }

          if (
            value.type !== 'MustacheStatement' ||
            value.path.type !== 'PathExpression' ||
            value.params.length ||
            value.hash.pairs.length ||
            !/^(?:this|@[A-Za-z_$][\w$]*|[A-Za-z_$][\w$]*)\.[A-Za-z_$][\w$]*(?:\.[A-Za-z_$][\w$]*)*$/.test(
              value.path.original
            )
          ) {
            report(
              node,
              `Cannot infer a writable object/property from @value (${describeValue(value)}). Add an explicit value-update handler if caller state must change.`
            );
            return;
          }
          const parts = value.path.original.split('.');
          const property = parts.pop();
          const object = parts.join('.');
          if (backing) {
            if (
              scopes.some((scope) =>
                [backing.on, backing.fn, backing.handler].some((name) => scope.has(name))
              )
            ) {
              report(node, 'A block parameter shadows a migration helper. No handlers were added.');
              return;
            }
            if (!backing.register(object, property, node, report)) return;
            node.modifiers.unshift(
              b.elementModifier(backing.on, [
                b.string('input'),
                b.sexpr(backing.fn, [b.path(backing.handler), b.path(object), b.string(property)]),
              ])
            );
            return;
          }
          if (object === 'this.args') {
            report(
              node,
              `Component argument "this.args.${property}" is read-only. Pass an update action from the parent component instead.`
            );
            return;
          }
          if (!helpersAvailable) {
            report(
              node,
              'Automatic migration requires ember-set-helper and ember-composable-helpers (or @nullvoxpopuli/ember-composable-helpers) as direct dependencies. Install them, or add a class handler manually. Use --helpers only if equivalent global helpers are already available.'
            );
            return;
          }
          if (scopes.some((scope) => ['on', 'pick', 'set'].some((name) => scope.has(name)))) {
            report(
              node,
              'A block parameter shadows on, pick, or set. Add a class handler manually.'
            );
            return;
          }
          node.modifiers.push(
            b.elementModifier('on', [
              b.string('input'),
              b.sexpr('pick', [
                b.string('target.value'),
                b.sexpr('set', [b.path(object), b.string(property)]),
              ]),
            ])
          );
        },
        exit() {
          scopes.pop();
          elements.pop();
        },
      },
    };
  });
};

module.exports.type = 'hbs';
