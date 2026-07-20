// SPDX-License-Identifier: GPL-3.0-only

#include "import_types.h"

#include <QDir>
#include <QFileInfo>
#include <QRegularExpression>

namespace {
QString jsonReferenceText(const QJsonValue &value)
{
    if (value.isString())
        return value.toString().trimmed();
    if (value.isDouble())
        return QString::number(value.toDouble(), 'g', 16);
    return {};
}
}

QStringList ImportRecipeData::effectiveCategories() const
{
    if (!categories.isEmpty())
        return categories;
    return legacyCategory.trimmed().isEmpty() ? QStringList{}
                                               : QStringList{legacyCategory};
}

QStringList ImportRecipeData::effectiveTags() const
{
    return tags.isEmpty() ? legacyTags : tags;
}

QList<const ImportIngredientData *> ImportRecipeData::ingredients() const
{
    QList<const ImportIngredientData *> result;
    for (const auto &set : ingredientSets) {
        for (const auto &ingredient : set.ingredients)
            result.append(&ingredient);
    }
    return result;
}

QStringList ImportRecipeData::referenceKeys() const
{
    QStringList result{importNameKey(name)};
    for (const auto &reference : externalReferences) {
        const QString text = jsonReferenceText(reference);
        if (!text.isEmpty())
            result.append(importNameKey(text));
    }
    result.removeDuplicates();
    return result;
}

ImportUnitRule ImportUnitMapping::normalize(const QString &value) const
{
    const auto found = aliases.constFind(importUnitKey(value));
    if (found != aliases.cend())
        return found.value();
    return {value.trimmed(), 1.0};
}

QString importNameKey(const QString &value)
{
    return value.simplified().toCaseFolded();
}

QString importUnitKey(const QString &value)
{
    QString result;
    for (const QChar character : value.trimmed().toCaseFolded()) {
        if (character.isLetterOrNumber())
            result.append(character);
    }
    return result;
}

QString resolveImportMediaPath(const ImportRecipeData &recipe,
                               const QString &reference)
{
    const QString normalized = QDir::fromNativeSeparators(reference.trimmed());
    if (normalized.isEmpty() || QDir::isAbsolutePath(normalized)
        || normalized.split('/').contains(QStringLiteral(".."))) {
        return {};
    }

    QDir base = QFileInfo(recipe.sourcePath).absoluteDir();
    QString fallback = base.absoluteFilePath(normalized);
    for (int level = 0; level <= 2; ++level) {
        const QString candidate = base.absoluteFilePath(normalized);
        if (QFileInfo::exists(candidate) && QFileInfo(candidate).isFile())
            return QDir::cleanPath(candidate);
        if (!base.cdUp())
            break;
    }
    return QDir::cleanPath(fallback);
}
