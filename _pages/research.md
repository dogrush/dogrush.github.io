---
permalink: /research/
title: "Research Overview"
author_profile: true
---

Our research group (CI-Lab) focuses on advancing the frontiers of intelligent computing through innovative research and development. Below are our main research interests.

{% for item in site.data.research %}
  {% include research-direction.html image=item.image title=item.title description=item.description %}
{% endfor %}
