---
permalink: /code/
title: "Software & Code"
description: "Source code and guides for CIMFlow, EmbodiRun and EmbodiInfer, covering compute-in-memory accelerators, robot deployment and embodied AI inference."
author_profile: true
---

{% for item in site.data.code_projects %}
  {% include project-card.html item=item %}
{% endfor %}
