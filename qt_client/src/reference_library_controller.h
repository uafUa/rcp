// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "recipe_types.h"

#include <QObject>
#include <QVariantList>
#include <QtQmlIntegration/qqmlintegration.h>

class ReferenceLibraryController : public QObject
{
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QString section READ section NOTIFY changed)
    Q_PROPERTY(QString title READ title NOTIFY changed)
    Q_PROPERTY(QString queryPlaceholder READ queryPlaceholder NOTIFY changed)
    Q_PROPERTY(QVariantList items READ items NOTIFY changed)
    Q_PROPERTY(QStringList primaryFilterOptions READ primaryFilterOptions NOTIFY changed)
    Q_PROPERTY(QStringList secondaryFilterOptions READ secondaryFilterOptions NOTIFY changed)
    Q_PROPERTY(QString primaryFilterSummary READ primaryFilterSummary NOTIFY changed)
    Q_PROPERTY(QString secondaryFilterSummary READ secondaryFilterSummary NOTIFY changed)
    Q_PROPERTY(bool loading READ loading NOTIFY changed)
    Q_PROPERTY(bool hasError READ hasError NOTIFY changed)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY changed)
    Q_PROPERTY(int sourceCount READ sourceCount NOTIFY changed)
    Q_PROPERTY(int visibleCount READ visibleCount NOTIFY changed)

public:
    explicit ReferenceLibraryController(QObject *parent = nullptr);

    QString section() const;
    QString title() const;
    QString queryPlaceholder() const;
    QVariantList items() const;
    QStringList primaryFilterOptions() const;
    QStringList secondaryFilterOptions() const;
    QString primaryFilterSummary() const;
    QString secondaryFilterSummary() const;
    bool loading() const;
    bool hasError() const;
    QString errorMessage() const;
    int sourceCount() const;
    int visibleCount() const;

    Q_INVOKABLE void showSection(const QString &section);
    Q_INVOKABLE void reload();
    Q_INVOKABLE void setQuery(const QString &query);
    Q_INVOKABLE void selectPrimaryFilter(const QString &filter);
    Q_INVOKABLE void selectSecondaryFilter(const QString &filter);
    Q_INVOKABLE bool isPrimaryFilterSelected(const QString &filter) const;

    void setMasterIngredients(const QList<MasterIngredientData> &ingredients);
    void setBakingForms(const QList<BakingFormData> &forms);
    void setMeasurementUnits(const QList<MeasurementUnitData> &units);
    void setLoadError(const QString &section, const QString &message);
    void invalidate();

signals:
    void changed();
    void loadRequested(const QString &section);

private:
    void requestCurrentSection();
    void rebuildItems();
    bool currentSectionLoaded() const;
    static QString dimensions(const BakingFormData &form);
    static QString measurementSystem(const QString &abbreviation);
    static QString formatNumber(double value);

    QString m_section = QStringLiteral("ingredients");
    QString m_query;
    QStringList m_selectedIngredientTaxonomies;
    QString m_formShape;
    QString m_unitEntity;
    QString m_unitSystem;
    QVariantList m_items;
    QString m_errorMessage;
    QList<MasterIngredientData> m_ingredients;
    QList<BakingFormData> m_forms;
    QList<MeasurementUnitData> m_units;
    bool m_ingredientsLoaded = false;
    bool m_formsLoaded = false;
    bool m_unitsLoaded = false;
    bool m_loading = false;
};
