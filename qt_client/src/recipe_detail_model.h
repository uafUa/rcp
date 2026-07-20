// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "recipe_types.h"

#include <QObject>
#include <QVariantList>
#include <QtQmlIntegration/qqmlintegration.h>

class RecipeDetailModel : public QObject
{
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool loading READ loading NOTIFY changed)
    Q_PROPERTY(bool scaling READ scaling NOTIFY changed)
    Q_PROPERTY(bool hasError READ hasError NOTIFY changed)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY changed)
    Q_PROPERTY(qint64 recipeId READ recipeId NOTIFY changed)
    Q_PROPERTY(QString title READ title NOTIFY changed)
    Q_PROPERTY(QString description READ description NOTIFY changed)
    Q_PROPERTY(QString category READ category NOTIFY changed)
    Q_PROPERTY(QString difficulty READ difficulty NOTIFY changed)
    Q_PROPERTY(QString tags READ tags NOTIFY changed)
    Q_PROPERTY(QString timeSummary READ timeSummary NOTIFY changed)
    Q_PROPERTY(QString servings READ servings NOTIFY changed)
    Q_PROPERTY(QString yieldDescription READ yieldDescription NOTIFY changed)
    Q_PROPERTY(QString temperature READ temperature NOTIFY changed)
    Q_PROPERTY(QString photoSource READ photoSource NOTIFY changed)
    Q_PROPERTY(QVariantList ingredients READ ingredients NOTIFY changed)
    Q_PROPERTY(QVariantList instructions READ instructions NOTIFY changed)
    Q_PROPERTY(QString importProvenance READ importProvenance NOTIFY changed)
    Q_PROPERTY(QVariantList originalMedia READ originalMedia NOTIFY changed)
    Q_PROPERTY(QVariantList bakingForms READ bakingForms NOTIFY changed)
    Q_PROPERTY(bool canScale READ canScale NOTIFY changed)
    Q_PROPERTY(qint64 selectedBakingFormId READ selectedBakingFormId NOTIFY changed)
    Q_PROPERTY(QString scalingFactor READ scalingFactor NOTIFY changed)
    Q_PROPERTY(QString scalingAdjustment READ scalingAdjustment NOTIFY changed)
    Q_PROPERTY(QString scalingWarnings READ scalingWarnings NOTIFY changed)

public:
    explicit RecipeDetailModel(QObject *parent = nullptr);

    bool loading() const;
    bool scaling() const;
    bool hasError() const;
    QString errorMessage() const;
    qint64 recipeId() const;
    QString title() const;
    QString description() const;
    QString category() const;
    QString difficulty() const;
    QString tags() const;
    QString timeSummary() const;
    QString servings() const;
    QString yieldDescription() const;
    QString temperature() const;
    QString photoSource() const;
    QVariantList ingredients() const;
    QVariantList instructions() const;
    QString importProvenance() const;
    QVariantList originalMedia() const;
    QVariantList bakingForms() const;
    bool canScale() const;
    qint64 selectedBakingFormId() const;
    QString scalingFactor() const;
    QString scalingAdjustment() const;
    QString scalingWarnings() const;

    void startLoading();
    void setRecipe(const RecipeDetailData &recipe,
                   const QList<BakingFormData> &forms);
    void setBakingForms(const QList<BakingFormData> &forms);
    void setPhoto(const QByteArray &bytes);
    void startScaling();
    void setScaledRecipe(const ScaledRecipeData &scaled, qint64 targetFormId);
    void restoreOriginalIngredients();
    void setLoadError(const QString &message);
    void setScalingError(const QString &message);

signals:
    void changed();

private:
    static QString formatQuantity(double quantity);
    static QString imageDataUrl(const QByteArray &bytes);
    static QVariantList ingredientRows(const QList<RecipeIngredientData> &ingredients,
                                       bool scaled);
    static QVariantList instructionRows(const QList<RecipeInstructionData> &instructions);
    static QVariantList originalMediaRows(const QList<OriginalMediaData> &media);
    static QVariantList formRows(const QList<BakingFormData> &forms);

    RecipeDetailData m_recipe;
    QList<BakingFormData> m_forms;
    QVariantList m_ingredients;
    QString m_photoSource;
    QString m_errorMessage;
    QString m_scalingFactor;
    QString m_scalingAdjustment;
    QString m_scalingWarnings;
    qint64 m_selectedBakingFormId = 0;
    bool m_loading = false;
    bool m_scaling = false;
};
