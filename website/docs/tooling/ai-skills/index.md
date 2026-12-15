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

HashiCorp design system AI skills are specialized tools that help you work with HDS components in your projects. Skills can be downloaded and added to your existing workflows.

## Available skills

<Doc::Cards::Deck @cols="2">
  {{#each this.skills as |skill|}}
    <Doc::AiSkill
      @title={{skill.title}}
      @caption={{skill.caption}}
      @pageUrl={{skill.pageUrl}}
      @downloadUrl={{skill.downloadUrl}}
    />
  {{/each}}
</Doc::Cards::Deck>
