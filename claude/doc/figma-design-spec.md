# Figma AI Design Spec: Measurement Units, Sub-Recipes & UI Extensions

> **Purpose**: This specification describes 5 new UI additions for the Pastry Recipe Management app. It is written as a structured prompt for Figma AI (or a designer) to generate screens/components that integrate with the existing design system defined in `DESIGN_SYSTEM.md`.

---

## Design System Reference

All new screens and components must use the existing design tokens:

- **Colors**: skyBlue `#7BA9D6`, sageGreen `#87B39F`, darkCharcoal `#2C3A42`, mediumGray `#6B7A82`, lightBlueGray `#D9E5EC`, paleSky `#E8F2F9`, white `#FFFFFF`, warning `#D4A574`, error `#C85C5C`
- **Typography**: Merriweather (serif) for desktop headings, Inter (sans-serif) for body and mobile headings
- **Spacing**: xs=4, sm=8, base=12, md=16, lg=24, xl=32, xxl=48
- **Radius**: small=6, medium=10, large=14
- **Breakpoints**: mobile <768, tablet 768-1024, desktop >1024
- **Components**: AppCard (white, 2px lightBlueGray border, medium/large radius), AppButton (primary/secondary/ghost/icon variants), AppTag (colored pill badge)

---

## 1. Measurement Units Library Screen

### Navigation
- Add a 5th navigation item to the sidebar/bottom nav: **"Units"** with icon `straighten` (ruler)
- Position: between "Forms" and after "Ingredients"
- Route: `/units`

### Desktop Layout (>1024px)
```
┌──────────────────────────────────────────────────────────────┐
│ [Sidebar]  │  MEASUREMENT UNITS                              │
│            │                                                  │
│  Recipes   │  [Search: "Search units..."]                    │
│  Shopping  │                                                  │
│  Ingredi.. │  ┌─── Filter Chips ────────────────────────┐   │
│  Forms     │  │ [All] [Weight] [Volume] [Count] [Length] │   │
│ >Units     │  └──────────────────────────────────────────┘   │
│            │                                                  │
│            │  ── WEIGHT ──────────────────────────────────   │
│            │  ┌──────────────────────────────────────────┐   │
│            │  │ gram (g)           1.0  ★ base     [Edit]│   │
│            │  │ kilogram (kg)      1000.0          [Edit]│   │
│            │  │ milligram (mg)     0.001           [Edit]│   │
│            │  │ ounce (oz)         28.3495         [Edit]│   │
│            │  │ pound (lb)         453.592         [Edit]│   │
│            │  └──────────────────────────────────────────┘   │
│            │                                                  │
│            │  ── VOLUME ──────────────────────────────────   │
│            │  ┌──────────────────────────────────────────┐   │
│            │  │ milliliter (ml)    1.0  ★ base     [Edit]│   │
│            │  │ liter (L)          1000.0          [Edit]│   │
│            │  │ teaspoon (tsp)     4.929           [Edit]│   │
│            │  │ ...                                      │   │
│            │  └──────────────────────────────────────────┘   │
│            │                                                  │
│            │                          [+ Add Unit] (FAB)     │
└──────────────────────────────────────────────────────────────┘
```

### Unit List Item
- Each row in an AppCard shows: **name** (Inter SemiBold 14px, darkCharcoal), **(abbreviation)** (Inter Regular 14px, mediumGray), **factor** (Inter Medium 13px, skyBlue, right-aligned), optional **★ base** tag (AppTag, sageGreen)
- Grouped by physical entity with section headers: entity name in Merriweather Bold 16px, skyBlue underline
- Edit button: AppButton ghost variant with pencil icon
- Delete: available only on non-base units with no ingredients referencing them; shows confirmation dialog

### Add/Edit Unit Dialog
- Modal dialog centered, max-width 440px, AppCard styling
- Title: "Add Measurement Unit" / "Edit Measurement Unit" (Merriweather Bold 18px)
- Fields:
  - **Name**: text input (e.g., "kilogram")
  - **Abbreviation**: text input, max 8 chars (e.g., "kg")
  - **Physical Entity**: dropdown selector (Weight / Volume / Count / Length / Temperature)
  - **Conversion Factor**: numeric input with helper text "1 [unit] = [factor] [base unit]"
  - **Description**: optional text area
  - **Is Base Unit**: toggle switch (disabled if another base unit exists for the entity)
- Actions: [Cancel] ghost button, [Save] primary button
- Validation: name and abbreviation required, factor > 0, unique abbreviation

### Mobile Layout (<768px)
- Full-width list, no grouping columns — just stacked cards
- Filter chips scroll horizontally
- FAB in bottom-right corner
- Add/Edit opens as full-screen bottom sheet instead of dialog

---

## 2. Sub-Recipe Picker (Ingredient Add/Edit Flow)

### Context
When adding or editing an ingredient in a recipe, the user should be able to mark it as a sub-recipe reference instead of a raw ingredient.

### Trigger
- In the ingredient add/edit form, add a toggle: **"This is a sub-recipe"** (switch)
- When toggled ON, the ingredient name/unit fields collapse and a sub-recipe picker appears

### Sub-Recipe Picker Bottom Sheet
```
┌──────────────────────────────────────────┐
│  Select Sub-Recipe                    [X] │
│                                           │
│  [Search recipes...]                      │
│                                           │
│  ┌─ Filter: [All] [Components] [Cakes] ─┐│
│                                           │
│  ┌───────────────────────────────────────┐│
│  │ 🍰 Pastry Cream                      ││
│  │    Component · 4 servings             ││
│  │    6 ingredients                      ││
│  └───────────────────────────────────────┘│
│  ┌───────────────────────────────────────┐│
│  │ 🍰 Chocolate Ganache                 ││
│  │    Component · 2 servings             ││
│  │    3 ingredients                      ││
│  └───────────────────────────────────────┘│
│                                           │
│  After selecting:                         │
│  ┌───────────────────────────────────────┐│
│  │ Using: Pastry Cream                   ││
│  │ Portions: [___1___] of 4 servings     ││
│  │ (Shows "Using 1 of 4 servings")      ││
│  └───────────────────────────────────────┘│
│                                           │
│  [Cancel]                    [Add to Recipe]│
└──────────────────────────────────────────┘
```

### Design Details
- Recipe cards in picker: AppCard with recipe icon (restaurant_menu), name (Inter SemiBold 15px), category tag (AppTag), servings count, ingredient count
- Search filters by recipe name
- Category filter chips: include "Components" category prominently
- Portions input: numeric stepper with label "of N servings"
- Selected state: card gets skyBlue left border (3px), paleSky background

---

## 3. Sub-Recipe Display in Recipe Detail

### Context
When a recipe contains sub-recipe ingredients, they should be visually distinct from regular ingredients and expandable to show the sub-recipe's own ingredients.

### Ingredient List Row — Sub-Recipe Variant
```
┌──────────────────────────────────────────────────┐
│ 🔗 Pastry Cream                    1 batch    ▶ │
│    Component · 4 servings                        │
│    ┌─ Expanded (when ▶ tapped) ─────────────────┐│
│    │  · 500 ml Whole Milk                        ││
│    │  · 100 g  Granulated Sugar                  ││
│    │  · 4 pc   Egg Yolks                         ││
│    │  · 40 g   Cornstarch                        ││
│    │  · 30 g   Unsalted Butter                   ││
│    │  · 5 ml   Vanilla Extract                   ││
│    │                                              ││
│    │  [View Full Recipe →]                        ││
│    └──────────────────────────────────────────────┘│
└──────────────────────────────────────────────────┘
```

### Design Details
- Sub-recipe row: left icon = `link` (skyBlue), not the standard bullet dot
- Name in Inter SemiBold 15px, darkCharcoal
- Subtitle: category AppTag + "N servings" in mediumGray
- Expand chevron: `chevron_right` rotates to `expand_more` when expanded (200ms ease)
- Expanded section: indented 28px from left, paleSky background with 6px radius, 8px padding
- Sub-ingredients listed with small dots (4px, lightBlueGray)
- "View Full Recipe" link: skyBlue, Inter Medium 13px, navigates to the sub-recipe's detail page
- When scaling is active: sub-recipe ingredients scale proportionally, shown in sageGreen with "[was X]" annotations (same as regular scaled ingredients)

---

## 4. Shopping List with Sub-Recipe Roll-Up Indicator

### Context
When a recipe with sub-recipe ingredients is added to the shopping list, the sub-recipe ingredients are automatically expanded and consolidated. The UI should show the source chain.

### Consolidated Ingredient Row — With Source Chain
```
Regular ingredient:
┌──────────────────────────────────────────────────┐
│ ☐  500 g  All-Purpose Flour                      │
│    Source: Classic Fruit Tart                     │
└──────────────────────────────────────────────────┘

Sub-recipe rolled-up ingredient:
┌──────────────────────────────────────────────────┐
│ ☐  500 ml  Whole Milk                            │
│    Source: Classic Fruit Tart > Pastry Cream      │
└──────────────────────────────────────────────────┘
```

### Design Details
- Source chain text: Inter Regular 12px, mediumGray, italic
- Chain separator: " > " with each recipe name in the chain
- When an ingredient appears from multiple sources, list all chains:
  ```
  Source: Chocolate Cake, Fruit Tart > Pastry Cream
  ```
- Source text uses `>` in skyBlue color to visually distinguish the nesting
- Optional: small `subdirectory_arrow_right` icon (12px, lightBlueGray) before sources that come from sub-recipes

### Grouping Enhancement
- Add a "Group by source" toggle (AppButton ghost, icon `account_tree`)
- When active: group ingredients under recipe headers, with sub-recipe ingredients nested under their parent recipe
- Default: flat consolidated list sorted alphabetically by category, then name

---

## 5. Unit Selector Component

### Context
Replace the free-text unit field in ingredient add/edit with a structured unit selector that references the MeasurementUnit library.

### Component: UnitSelector
```
┌──────────────────────────────────────┐
│ Unit                                  │
│ ┌──────────────────────────────────┐ │
│ │ g ▼                              │ │
│ └──────────────────────────────────┘ │
│                                      │
│ Dropdown (when open):                │
│ ┌──────────────────────────────────┐ │
│ │ 🔍 Search units...               │ │
│ │ ── Weight ──────────────────── │ │
│ │  g     gram                    │ │
│ │  kg    kilogram                │ │
│ │  oz    ounce                   │ │
│ │  lb    pound                   │ │
│ │ ── Volume ──────────────────── │ │
│ │  ml    milliliter              │ │
│ │  L     liter                   │ │
│ │  tsp   teaspoon                │ │
│ │  tbsp  tablespoon              │ │
│ │  cup   cup                     │ │
│ │ ── Count ───────────────────── │ │
│ │  pc    piece                   │ │
│ │  whole whole                   │ │
│ │  batch batch                   │ │
│ │ ────────────────────────────── │ │
│ │  ✏️ Custom unit...              │ │
│ └──────────────────────────────────┘ │
└──────────────────────────────────────┘
```

### Design Details
- Collapsed state: shows abbreviation in selected unit's color (skyBlue for weight, sageGreen for volume, mediumGray for count)
- Dropdown: grouped by physical entity with section headers
- Each option: abbreviation (Inter SemiBold 14px, 40px width, left-aligned) + full name (Inter Regular 14px, mediumGray)
- Search field at top filters across all entities
- "Custom unit..." fallback at bottom for units not in the library — opens a text field
- Selected item has paleSky background and skyBlue left border
- Entity section headers: Inter Bold 11px, uppercase, mediumGray, with horizontal divider
- On selection: if an amount is already entered and the physical entity matches, auto-convert the amount (e.g., changing from "g" to "kg" divides amount by 1000)

### Integration Points
- Used in: Recipe ingredient add/edit form, Recipe detail page form selector (future), Shopping list manual add
- Replaces: all existing free-text `unit` input fields

---

## Screen Flow Summary

```
Sidebar Navigation (5 items):
├── Recipes ─── Recipe List ─── Recipe Detail
│                                  ├── Ingredients (with sub-recipe rows)
│                                  ├── Form Scaling (existing)
│                                  └── Add to Shopping List
├── Shopping ─── Shopping List (with roll-up indicators)
├── Ingredients ─── Ingredient Library (existing)
├── Forms ─── Form Library (existing)
└── Units ─── Measurement Units Library (NEW)
                 └── Add/Edit Unit Dialog
```

### Recipe Edit Flow (future):
```
Add Ingredient → Toggle "Sub-recipe?"
  ├── NO: Name + Amount + UnitSelector + Notes
  └── YES: Sub-Recipe Picker → Select Recipe → Set Portions
```
