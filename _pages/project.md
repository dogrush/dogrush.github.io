---
description: "Explore projects on efficient LLM inference, training infrastructure, real-time robotics, compute-in-memory systems and cryptographic accelerators."
permalink: /project/
title: "Ongoing Projects"
author_profile: true
---

<nav class="project-index" aria-label="Projects on this page">
  {% for project in site.data.projects %}
    <a href="#{{ project.id }}">{{ project.short_title | escape }}</a>
  {% endfor %}
</nav>

{% for project in site.data.projects %}
  {% include research-topic.html item=project first=forloop.first %}
{% endfor %}
