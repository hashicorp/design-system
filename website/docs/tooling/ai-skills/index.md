---
title: AI skills
description: Boost your LLM with Helios-specific skills.
caption: Boost your LLM with Helios-specific skills.
previewImage: assets/illustrations/tooling/ai-skills.jpg
layout:
  sidecar: false
navigation:
  keywords:
    - llm
    - ai
    - components
    - documentation
---

HashiCorp design system AI skills are specialized tools that help you work with HDS components and styles in your projects.

## Available skills

<ul>
  {{#each this.skills as |skill|}}
    <li><a href={{skill.url}}>{{skill.title}}</a> — {{skill.caption}}</li>
  {{/each}}
</ul>
