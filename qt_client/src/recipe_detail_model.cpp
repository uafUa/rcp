// SPDX-License-Identifier: GPL-3.0-only

#include "recipe_detail_model.h"

#include <QBuffer>
#include <QFileInfo>
#include <QImageReader>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QVariantMap>

#include <cmath>

RecipeDetailModel::RecipeDetailModel(QObject *parent)
    : QObject(parent)
{
}

bool RecipeDetailModel::loading() const { return m_loading; }
bool RecipeDetailModel::scaling() const { return m_scaling; }
bool RecipeDetailModel::hasError() const { return !m_errorMessage.isEmpty(); }
QString RecipeDetailModel::errorMessage() const { return m_errorMessage; }
qint64 RecipeDetailModel::recipeId() const { return m_recipe.id; }
QString RecipeDetailModel::title() const { return m_recipe.name; }
QString RecipeDetailModel::description() const { return m_recipe.description; }
QString RecipeDetailModel::category() const { return m_recipe.category; }
QString RecipeDetailModel::difficulty() const { return m_recipe.difficulty; }
QString RecipeDetailModel::tags() const { return m_recipe.tags.join(QStringLiteral("  /  ")); }
QString RecipeDetailModel::yieldDescription() const { return m_recipe.yieldDescription; }
QString RecipeDetailModel::photoSource() const { return m_photoSource; }
QVariantList RecipeDetailModel::ingredients() const { return m_ingredients; }
QVariantList RecipeDetailModel::instructions() const
{
    return instructionRows(m_recipe.instructions);
}
QString RecipeDetailModel::importProvenance() const
{
    if (m_recipe.importMetadataJson.trimmed().isEmpty())
        return {};

    QJsonParseError error;
    const QJsonDocument document = QJsonDocument::fromJson(
        m_recipe.importMetadataJson.toUtf8(), &error);
    if (error.error != QJsonParseError::NoError || !document.isObject())
        return tr("Import metadata is stored, but is not valid JSON.");

    const QJsonObject metadata = document.object();
    QStringList rows;
    const QString schema = metadata.value(QStringLiteral("schema")).toString();
    if (!schema.isEmpty())
        rows.append(tr("Schema: %1").arg(schema));
    const QString importFile = metadata.value(QStringLiteral("import_file")).toString();
    if (!importFile.isEmpty())
        rows.append(tr("Import file: %1").arg(importFile));
    for (const auto &value : metadata.value(QStringLiteral("sources")).toArray()) {
        const QJsonObject source = value.toObject();
        const QString type = source.value(QStringLiteral("type")).toString();
        QString label = source.value(QStringLiteral("title")).toString();
        if (label.isEmpty())
            label = source.value(QStringLiteral("file")).toString();
        if (label.isEmpty())
            label = source.value(QStringLiteral("url")).toString();
        if (!label.isEmpty()) {
            rows.append(type.isEmpty() ? tr("Source: %1").arg(label)
                                       : tr("Source (%1): %2").arg(type, label));
        }
    }
    return rows.join(QLatin1Char('\n'));
}
QVariantList RecipeDetailModel::originalMedia() const
{
    return originalMediaRows(m_recipe.originalMedia);
}
QVariantList RecipeDetailModel::bakingForms() const { return formRows(m_forms); }
bool RecipeDetailModel::canScale() const { return m_recipe.originalFormId > 0; }
qint64 RecipeDetailModel::selectedBakingFormId() const
{
    return m_selectedBakingFormId;
}
QString RecipeDetailModel::scalingFactor() const { return m_scalingFactor; }
QString RecipeDetailModel::scalingAdjustment() const { return m_scalingAdjustment; }
QString RecipeDetailModel::scalingWarnings() const { return m_scalingWarnings; }

QString RecipeDetailModel::timeSummary() const
{
    const int total = m_recipe.prepTimeMinutes + m_recipe.bakeTimeMinutes;
    QStringList values;
    if (m_recipe.prepTimeMinutes > 0)
        values.append(tr("Prep %1 min").arg(m_recipe.prepTimeMinutes));
    if (m_recipe.bakeTimeMinutes > 0)
        values.append(tr("Bake %1 min").arg(m_recipe.bakeTimeMinutes));
    if (total > 0)
        values.append(tr("Total %1 min").arg(total));
    return values.join(QStringLiteral("  /  "));
}

QString RecipeDetailModel::servings() const
{
    return m_recipe.servings > 0 ? tr("%1 servings").arg(m_recipe.servings) : QString();
}

QString RecipeDetailModel::temperature() const
{
    return m_recipe.bakeTemperature > 0
        ? tr("%1 degrees").arg(m_recipe.bakeTemperature) : QString();
}

void RecipeDetailModel::startLoading()
{
    m_loading = true;
    m_errorMessage.clear();
    emit changed();
}

void RecipeDetailModel::setRecipe(const RecipeDetailData &recipe,
                                  const QList<BakingFormData> &forms)
{
    m_recipe = recipe;
    m_forms = forms;
    m_ingredients = ingredientRows(recipe.ingredients, false);
    m_photoSource.clear();
    m_errorMessage.clear();
    m_scalingFactor.clear();
    m_scalingAdjustment.clear();
    m_scalingWarnings.clear();
    m_selectedBakingFormId = 0;
    m_loading = false;
    m_scaling = false;
    emit changed();
}

void RecipeDetailModel::setBakingForms(const QList<BakingFormData> &forms)
{
    m_forms = forms;
    emit changed();
}

void RecipeDetailModel::setPhoto(const QByteArray &bytes)
{
    m_photoSource = imageDataUrl(bytes);
    emit changed();
}

void RecipeDetailModel::startScaling()
{
    m_scaling = true;
    m_scalingWarnings.clear();
    emit changed();
}

void RecipeDetailModel::setScaledRecipe(const ScaledRecipeData &scaled,
                                        qint64 targetFormId)
{
    m_ingredients = ingredientRows(scaled.ingredients, true);
    m_selectedBakingFormId = targetFormId;
    m_scalingFactor = tr("%1x quantities").arg(scaled.scalingFactor, 0, 'f', 2);

    QStringList adjustments;
    if (scaled.adjustedBakeTimeMinutes > 0)
        adjustments.append(tr("Bake %1 min").arg(scaled.adjustedBakeTimeMinutes));
    if (scaled.adjustedTemperature > 0)
        adjustments.append(tr("%1 degrees").arg(scaled.adjustedTemperature));
    adjustments.append(scaled.adjustmentNotes);
    m_scalingAdjustment = adjustments.join(QStringLiteral("  /  "));
    m_scalingWarnings = scaled.warnings.join(QLatin1Char('\n'));
    m_scaling = false;
    emit changed();
}

void RecipeDetailModel::restoreOriginalIngredients()
{
    m_ingredients = ingredientRows(m_recipe.ingredients, false);
    m_scalingFactor.clear();
    m_scalingAdjustment.clear();
    m_scalingWarnings.clear();
    m_selectedBakingFormId = 0;
    m_scaling = false;
    emit changed();
}

void RecipeDetailModel::setLoadError(const QString &message)
{
    m_loading = false;
    m_errorMessage = message;
    emit changed();
}

void RecipeDetailModel::setScalingError(const QString &message)
{
    m_scaling = false;
    m_scalingWarnings = message;
    emit changed();
}

QString RecipeDetailModel::formatQuantity(double quantity)
{
    if (std::abs(quantity - std::round(quantity)) < 0.000001)
        return QString::number(quantity, 'f', 0);
    return QString::number(quantity, 'f', std::abs(quantity) < 10.0 ? 2 : 1)
        .remove(QRegularExpression(QStringLiteral("0+$")))
        .remove(QRegularExpression(QStringLiteral("\\.$")));
}

QString RecipeDetailModel::imageDataUrl(const QByteArray &bytes)
{
    QByteArray format = "jpeg";
    QBuffer buffer;
    buffer.setData(bytes);
    if (buffer.open(QIODevice::ReadOnly)) {
        const QByteArray detected = QImageReader(&buffer).format();
        if (!detected.isEmpty())
            format = detected.toLower();
    }
    return QStringLiteral("data:image/%1;base64,%2")
        .arg(QString::fromLatin1(format), QString::fromLatin1(bytes.toBase64()));
}

QVariantList RecipeDetailModel::ingredientRows(
    const QList<RecipeIngredientData> &ingredients, bool scaled)
{
    QVariantList rows;
    rows.reserve(ingredients.size());
    for (const auto &ingredient : ingredients) {
        rows.append(QVariantMap{
            {QStringLiteral("section"), ingredient.section},
            {QStringLiteral("showSection"), ingredient.showSection},
            {QStringLiteral("name"), ingredient.name},
            {QStringLiteral("quantity"), formatQuantity(ingredient.quantity)},
            {QStringLiteral("unit"), ingredient.unit},
            {QStringLiteral("notes"), ingredient.notes},
            {QStringLiteral("scaled"), scaled},
            {QStringLiteral("originalQuantity"),
             ingredient.hasOriginalQuantity
                 ? formatQuantity(ingredient.originalQuantity) : QString()},
            {QStringLiteral("showOriginal"),
             scaled && ingredient.hasOriginalQuantity},
            {QStringLiteral("isSubRecipe"), ingredient.isSubRecipe},
            {QStringLiteral("subRecipeId"), ingredient.subRecipeId},
            {QStringLiteral("subRecipeName"), ingredient.subRecipeName},
        });
    }
    return rows;
}

QVariantList RecipeDetailModel::instructionRows(
    const QList<RecipeInstructionData> &instructions)
{
    QVariantList rows;
    rows.reserve(instructions.size());
    for (const auto &instruction : instructions) {
        rows.append(QVariantMap{
            {QStringLiteral("step"), instruction.stepNumber},
            {QStringLiteral("description"), instruction.description},
            {QStringLiteral("duration"), instruction.durationMinutes > 0
                 ? tr("%1 min").arg(instruction.durationMinutes) : QString()},
        });
    }
    return rows;
}

QVariantList RecipeDetailModel::originalMediaRows(
    const QList<OriginalMediaData> &media)
{
    QVariantList rows;
    rows.reserve(media.size());
    for (const auto &item : media) {
        QString title = item.sourceTitle.trimmed();
        if (title.isEmpty() && !item.sourcePath.isEmpty())
            title = QFileInfo(item.sourcePath).fileName();
        if (title.isEmpty())
            title = item.sourceUrl;
        if (title.isEmpty())
            title = item.mediaType;

        QStringList locations;
        if (!item.sourcePath.isEmpty())
            locations.append(item.sourcePath);
        if (!item.sourceUrl.isEmpty())
            locations.append(item.sourceUrl);
        rows.append(QVariantMap{
            {QStringLiteral("title"), title},
            {QStringLiteral("type"), item.mediaType},
            {QStringLiteral("location"), locations.join(QLatin1Char('\n'))},
            {QStringLiteral("description"), item.description},
            {QStringLiteral("linked"), item.importedPhotoId > 0},
            {QStringLiteral("status"), item.importedPhotoId > 0
                 ? tr("Linked to imported photo %1").arg(item.importedPhotoId)
                 : tr("Original reference only")},
        });
    }
    return rows;
}

QVariantList RecipeDetailModel::formRows(const QList<BakingFormData> &forms)
{
    QVariantList rows{{QVariantMap{
        {QStringLiteral("id"), 0},
        {QStringLiteral("label"), tr("Original quantities")},
    }}};
    for (const auto &form : forms) {
        rows.append(QVariantMap{
            {QStringLiteral("id"), form.id},
            {QStringLiteral("label"), tr("%1 (%2 ml)")
                 .arg(form.name).arg(form.volumeMl, 0, 'f', 0)},
        });
    }
    return rows;
}
