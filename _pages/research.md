---
description: "Research at the Computational Intelligence Lab spans intelligent computing architectures, machine learning systems and embodied intelligence."
permalink: /research/
title: "Research Overview"
author_profile: true
---

I lead the [Computational Intelligence Lab (CI-Lab)]({{ site.author.uri }}) at Beihang University. We study how to train large models, run them on small devices, and help robots respond in real time.

{% for area in site.data.research %}
  {% assign projects = site.data.projects | where: "area", area.id %}
  {% include research-topic.html item=area projects=projects first=forloop.first %}
{% endfor %}
