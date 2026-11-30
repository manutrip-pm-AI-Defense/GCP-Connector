# AI Defense — Magnetic Design System Reference

> **Last updated:** 2026-04-10
> **Classification:** Internal

---

## Overview

AI Defense uses **Cisco's Magnetic Design System** for all user interface components. Magnetic is Cisco's enterprise design system providing consistent, accessible, and scalable UI components across Cisco products.

---

## Component Library

- **Artifactory:** https://artifactory.devhub-cloud.cisco.com/ui/packages
- All UI components used in AI Defense should come from the Magnetic component library
- Custom components should only be created when Magnetic does not provide an adequate solution, and should follow Magnetic design tokens and patterns

---

## PRD and Design Requirements

- All PRDs that include UI components **must reference Magnetic components** by name
- Wireframes and mockups should use Magnetic components from the shared design library
- Design review should verify **Magnetic consistency** — deviations require explicit justification

---

## Design Authority by Area

Each designer is the authority on Magnetic usage within their domain:

| Designer | Area of Authority |
|---|---|
| Mahit | Validation UI |
| Rashmi | Runtime UI |
| Kunal Kashyap | Asset Governance UI |
| Jie Zhou | DevEx & Hybrid Deployment UI |
| Catalin Chris | Platform UI |

All designers report to **Vinit** (Design Lead), who has final authority on Magnetic compliance and design system decisions.

---

## Working with Magnetic

### For PMs
1. When writing PRDs with UI requirements, reference Magnetic components
2. Before proposing new UI patterns, check if Magnetic already provides a solution
3. Engage your area's designer early for UI-related features
4. During design review, verify that mockups use Magnetic components

### For Engineers
1. Use the Magnetic component library from Artifactory
2. Don't build custom components when Magnetic provides an equivalent
3. Follow Magnetic design tokens (colors, spacing, typography)
4. Consult with the designer for your area before deviating from standard patterns

---

## AI Defense Design Principles

> _This section to be filled by the Design team (Vinit + designers)_

_Placeholder — the design team should define AI Defense-specific design principles that complement Magnetic. Consider:_

- _How should risk/threat information be visualized?_
- _What interaction patterns work best for security workflows?_
- _How should scan results and findings be presented?_
- _What density and information architecture principles apply?_
- _How should we handle progressive disclosure of complex AI security data?_

---

## How to Use This Document

- Reference when writing PRDs with UI components
- Check Magnetic component availability before proposing custom UI
- Route design questions to the appropriate area designer
- Ensure design reviews validate Magnetic compliance
