// SPDX-License-Identifier: GPL-3.0-only

#include "reference_library_controller.h"

#include <QRegularExpression>
#include <QSet>
#include <QVariantMap>

#include <algorithm>
#include <cmath>

namespace {
const QString ingredientsSection = QStringLiteral("ingredients");
const QString formsSection = QStringLiteral("forms");
const QString unitsSection = QStringLiteral("units");

QStringList sortedValues(const QSet<QString> &values)
{
    QStringList result = values.values();
    result.sort(Qt::CaseInsensitive);
    return result;
}
}

ReferenceLibraryController::ReferenceLibraryController(QObject *parent)
    : QObject(parent)
{
}

QString ReferenceLibraryController::section() const { return m_section; }

QString ReferenceLibraryController::title() const
{
    if (m_section == formsSection)
        return tr("Baking forms");
    if (m_section == unitsSection)
        return tr("Measurement units");
    return tr("Ingredient library");
}

QString ReferenceLibraryController::queryPlaceholder() const
{
    if (m_section == formsSection)
        return tr("Search forms by name or shape");
    if (m_section == unitsSection)
        return tr("Search units or abbreviations");
    return tr("Search ingredients");
}

QVariantList ReferenceLibraryController::items() const { return m_items; }

QStringList ReferenceLibraryController::primaryFilterOptions() const
{
    QSet<QString> values;
    QString allLabel;
    if (m_section == ingredientsSection) {
        allLabel = tr("All taxonomies");
        for (const auto &ingredient : m_ingredients) {
            for (const auto &taxonomy : ingredient.taxonomyNames) {
                if (!taxonomy.trimmed().isEmpty())
                    values.insert(taxonomy.trimmed());
            }
        }
    } else if (m_section == formsSection) {
        allLabel = tr("All shapes");
        for (const auto &form : m_forms) {
            if (!form.shape.trimmed().isEmpty())
                values.insert(form.shape.trimmed());
        }
    } else {
        allLabel = tr("All entities");
        for (const auto &unit : m_units) {
            if (!unit.physicalEntity.trimmed().isEmpty())
                values.insert(unit.physicalEntity.trimmed());
        }
    }
    QStringList result = sortedValues(values);
    result.prepend(allLabel);
    return result;
}

QStringList ReferenceLibraryController::secondaryFilterOptions() const
{
    if (m_section != unitsSection)
        return {};
    QSet<QString> systems;
    for (const auto &unit : m_units)
        systems.insert(measurementSystem(unit.abbreviation));
    QStringList result = sortedValues(systems);
    result.prepend(tr("All systems"));
    return result;
}

QString ReferenceLibraryController::primaryFilterSummary() const
{
    if (m_section == ingredientsSection) {
        if (m_selectedIngredientTaxonomies.isEmpty())
            return tr("All taxonomies");
        if (m_selectedIngredientTaxonomies.size() == 1)
            return m_selectedIngredientTaxonomies.constFirst();
        return tr("%1 taxonomies").arg(m_selectedIngredientTaxonomies.size());
    }
    if (m_section == formsSection)
        return m_formShape.isEmpty() ? tr("All shapes") : m_formShape;
    return m_unitEntity.isEmpty() ? tr("All entities") : m_unitEntity;
}

QString ReferenceLibraryController::secondaryFilterSummary() const
{
    return m_unitSystem.isEmpty() ? tr("All systems") : m_unitSystem;
}

bool ReferenceLibraryController::loading() const { return m_loading; }
bool ReferenceLibraryController::hasError() const { return !m_errorMessage.isEmpty(); }
QString ReferenceLibraryController::errorMessage() const { return m_errorMessage; }

int ReferenceLibraryController::sourceCount() const
{
    if (m_section == formsSection)
        return m_forms.size();
    if (m_section == unitsSection)
        return m_units.size();
    return m_ingredients.size();
}

int ReferenceLibraryController::visibleCount() const { return m_items.size(); }

void ReferenceLibraryController::showSection(const QString &section)
{
    if (section != ingredientsSection && section != formsSection
        && section != unitsSection) {
        return;
    }
    const bool changedSection = m_section != section;
    m_section = section;
    if (changedSection) {
        m_query.clear();
        m_errorMessage.clear();
    }
    if (!currentSectionLoaded()) {
        requestCurrentSection();
        return;
    }
    m_loading = false;
    rebuildItems();
}

void ReferenceLibraryController::reload()
{
    if (m_section == ingredientsSection)
        m_ingredientsLoaded = false;
    else if (m_section == formsSection)
        m_formsLoaded = false;
    else
        m_unitsLoaded = false;
    requestCurrentSection();
}

void ReferenceLibraryController::setQuery(const QString &query)
{
    const QString normalized = query.trimmed();
    if (m_query == normalized)
        return;
    m_query = normalized;
    rebuildItems();
}

void ReferenceLibraryController::selectPrimaryFilter(const QString &filter)
{
    const QString allLabel = primaryFilterOptions().value(0);
    if (m_section == ingredientsSection) {
        if (filter == allLabel) {
            m_selectedIngredientTaxonomies.clear();
        } else if (m_selectedIngredientTaxonomies.contains(filter)) {
            m_selectedIngredientTaxonomies.removeAll(filter);
        } else {
            m_selectedIngredientTaxonomies.append(filter);
            m_selectedIngredientTaxonomies.sort(Qt::CaseInsensitive);
        }
    } else if (m_section == formsSection) {
        m_formShape = filter == allLabel ? QString() : filter;
    } else {
        m_unitEntity = filter == allLabel ? QString() : filter;
    }
    rebuildItems();
}

void ReferenceLibraryController::selectSecondaryFilter(const QString &filter)
{
    const QString allLabel = secondaryFilterOptions().value(0);
    m_unitSystem = filter == allLabel ? QString() : filter;
    rebuildItems();
}

bool ReferenceLibraryController::isPrimaryFilterSelected(const QString &filter) const
{
    if (m_section == ingredientsSection) {
        return m_selectedIngredientTaxonomies.isEmpty()
            ? filter == primaryFilterOptions().value(0)
            : m_selectedIngredientTaxonomies.contains(filter);
    }
    if (m_section == formsSection) {
        return m_formShape.isEmpty()
            ? filter == primaryFilterOptions().value(0) : filter == m_formShape;
    }
    return m_unitEntity.isEmpty()
        ? filter == primaryFilterOptions().value(0) : filter == m_unitEntity;
}

void ReferenceLibraryController::setMasterIngredients(
    const QList<MasterIngredientData> &ingredients)
{
    m_ingredients = ingredients;
    m_ingredientsLoaded = true;
    if (m_section == ingredientsSection) {
        m_loading = false;
        m_errorMessage.clear();
        rebuildItems();
    }
}

void ReferenceLibraryController::setBakingForms(const QList<BakingFormData> &forms)
{
    m_forms = forms;
    m_formsLoaded = true;
    if (m_section == formsSection) {
        m_loading = false;
        m_errorMessage.clear();
        rebuildItems();
    }
}

void ReferenceLibraryController::setMeasurementUnits(
    const QList<MeasurementUnitData> &units)
{
    m_units = units;
    m_unitsLoaded = true;
    if (m_section == unitsSection) {
        m_loading = false;
        m_errorMessage.clear();
        rebuildItems();
    }
}

void ReferenceLibraryController::setLoadError(const QString &section,
                                              const QString &message)
{
    if (section != m_section)
        return;
    m_loading = false;
    m_errorMessage = message;
    emit changed();
}

void ReferenceLibraryController::invalidate()
{
    m_ingredientsLoaded = false;
    m_formsLoaded = false;
    m_unitsLoaded = false;
    m_ingredients.clear();
    m_forms.clear();
    m_units.clear();
    m_items.clear();
    m_errorMessage.clear();
    m_loading = false;
    emit changed();
}

void ReferenceLibraryController::requestCurrentSection()
{
    m_loading = true;
    m_errorMessage.clear();
    m_items.clear();
    emit changed();
    emit loadRequested(m_section);
}

void ReferenceLibraryController::rebuildItems()
{
    QVariantList items;
    if (m_section == ingredientsSection) {
        for (const auto &ingredient : m_ingredients) {
            const bool matchesQuery = m_query.isEmpty()
                || ingredient.name.contains(m_query, Qt::CaseInsensitive)
                || ingredient.category.contains(m_query, Qt::CaseInsensitive)
                || std::any_of(ingredient.taxonomyNames.cbegin(),
                               ingredient.taxonomyNames.cend(),
                               [this](const QString &taxonomy) {
                    return taxonomy.contains(m_query, Qt::CaseInsensitive);
                });
            const bool matchesTaxonomy = m_selectedIngredientTaxonomies.isEmpty()
                || std::any_of(m_selectedIngredientTaxonomies.cbegin(),
                               m_selectedIngredientTaxonomies.cend(),
                               [&ingredient](const QString &selected) {
                    return ingredient.taxonomyNames.contains(selected,
                                                             Qt::CaseInsensitive);
                });
            if (!matchesQuery || !matchesTaxonomy)
                continue;

            QStringList nutrition;
            if (ingredient.densityGMl > 0.0)
                nutrition.append(tr("Density %1 g/ml").arg(formatNumber(ingredient.densityGMl)));
            if (ingredient.proteinContent > 0.0)
                nutrition.append(tr("Protein %1%").arg(formatNumber(ingredient.proteinContent)));
            if (ingredient.fatContent > 0.0)
                nutrition.append(tr("Fat %1%").arg(formatNumber(ingredient.fatContent)));
            if (ingredient.moistureContent > 0.0)
                nutrition.append(tr("Moisture %1%").arg(formatNumber(ingredient.moistureContent)));
            if (!ingredient.glutenLevel.isEmpty())
                nutrition.append(tr("Gluten %1").arg(ingredient.glutenLevel));
            items.append(QVariantMap{
                {QStringLiteral("id"), ingredient.id},
                {QStringLiteral("title"), ingredient.name},
                {QStringLiteral("subtitle"), ingredient.category},
                {QStringLiteral("badge"), ingredient.category},
                {QStringLiteral("detailPrimary"), ingredient.commonUnits.isEmpty()
                     ? QString() : tr("Common units: %1").arg(ingredient.commonUnits.join(", "))},
                {QStringLiteral("detailSecondary"), ingredient.taxonomyNames.join(QStringLiteral("  /  "))},
                {QStringLiteral("description"), nutrition.join(QStringLiteral("  |  "))},
                {QStringLiteral("footer"), ingredient.substitutions.isEmpty()
                     ? QString() : tr("Substitutions: %1").arg(ingredient.substitutions.join(", "))},
                {QStringLiteral("emphasized"), false},
            });
        }
    } else if (m_section == formsSection) {
        for (const auto &form : m_forms) {
            if ((!m_query.isEmpty()
                 && !form.name.contains(m_query, Qt::CaseInsensitive)
                 && !form.shape.contains(m_query, Qt::CaseInsensitive))
                || (!m_formShape.isEmpty()
                    && form.shape.compare(m_formShape, Qt::CaseInsensitive) != 0)) {
                continue;
            }
            items.append(QVariantMap{
                {QStringLiteral("id"), form.id},
                {QStringLiteral("title"), form.name},
                {QStringLiteral("subtitle"), form.shape},
                {QStringLiteral("badge"), form.shape},
                {QStringLiteral("detailPrimary"), dimensions(form)},
                {QStringLiteral("detailSecondary"), tr("%1 ml  /  %2 cm2")
                     .arg(formatNumber(form.volumeMl), formatNumber(form.surfaceAreaCm2))},
                {QStringLiteral("description"), form.volumeMl >= 1000.0
                     ? tr("%1 litres capacity").arg(formatNumber(form.volumeMl / 1000.0))
                     : QString()},
                {QStringLiteral("footer"), form.isStandard
                     ? tr("Standard form") : tr("Custom form")},
                {QStringLiteral("emphasized"), form.isStandard},
            });
        }
    } else {
        for (const auto &unit : m_units) {
            const QString system = measurementSystem(unit.abbreviation);
            if ((!m_query.isEmpty()
                 && !unit.name.contains(m_query, Qt::CaseInsensitive)
                 && !unit.abbreviation.contains(m_query, Qt::CaseInsensitive))
                || (!m_unitEntity.isEmpty() && unit.physicalEntity != m_unitEntity)
                || (!m_unitSystem.isEmpty() && system != m_unitSystem)) {
                continue;
            }
            items.append(QVariantMap{
                {QStringLiteral("id"), unit.id},
                {QStringLiteral("title"), unit.name},
                {QStringLiteral("subtitle"), unit.abbreviation},
                {QStringLiteral("badge"), unit.physicalEntity},
                {QStringLiteral("detailPrimary"), system},
                {QStringLiteral("detailSecondary"), tr("Base factor %1")
                     .arg(formatNumber(unit.toBaseFactor))},
                {QStringLiteral("description"), unit.description},
                {QStringLiteral("footer"), unit.isBaseUnit
                     ? tr("Base unit") : QString()},
                {QStringLiteral("emphasized"), unit.isBaseUnit},
            });
        }
    }
    m_items = std::move(items);
    emit changed();
}

bool ReferenceLibraryController::currentSectionLoaded() const
{
    if (m_section == formsSection)
        return m_formsLoaded;
    if (m_section == unitsSection)
        return m_unitsLoaded;
    return m_ingredientsLoaded;
}

QString ReferenceLibraryController::dimensions(const BakingFormData &form)
{
    if (form.hasDiameter) {
        return form.hasHeight
            ? tr("Diameter %1 x %2 cm").arg(formatNumber(form.diameterCm),
                                             formatNumber(form.heightCm))
            : tr("Diameter %1 cm").arg(formatNumber(form.diameterCm));
    }
    if (form.hasLength && form.hasWidth) {
        if (form.hasHeight)
            return tr("%1 x %2 x %3 cm")
                .arg(formatNumber(form.lengthCm), formatNumber(form.widthCm),
                     formatNumber(form.heightCm));
        return tr("%1 x %2 cm")
            .arg(formatNumber(form.lengthCm), formatNumber(form.widthCm));
    }
    return tr("Dimensions not specified");
}

QString ReferenceLibraryController::measurementSystem(const QString &abbreviation)
{
    const QString normalized = abbreviation.trimmed().toLower();
    static const QSet<QString> imperial{
        QStringLiteral("oz"), QStringLiteral("lb"), QStringLiteral("fl oz"),
        QStringLiteral("cup"), QStringLiteral("tsp"), QStringLiteral("tbsp"),
    };
    static const QSet<QString> universal{
        QStringLiteral("pc"), QStringLiteral("dozen"), QStringLiteral("pinch"),
        QStringLiteral("sprig"), QStringLiteral("whole"), QStringLiteral("batch"),
    };
    if (imperial.contains(normalized))
        return tr("Imperial");
    if (universal.contains(normalized))
        return tr("Universal");
    return tr("Metric");
}

QString ReferenceLibraryController::formatNumber(double value)
{
    if (std::abs(value - std::round(value)) < 0.000001)
        return QString::number(value, 'f', 0);
    return QString::number(value, 'f', std::abs(value) < 10.0 ? 3 : 1)
        .remove(QRegularExpression(QStringLiteral("0+$")))
        .remove(QRegularExpression(QStringLiteral("\\.$")));
}
