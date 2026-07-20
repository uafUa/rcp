// SPDX-License-Identifier: GPL-3.0-only

#include "import_bundle_loader.h"

#include <QtCore/private/qzipreader_p.h>

#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
#include <QSet>

#include <algorithm>
#include <limits>

namespace {
constexpr int maximumArchiveEntries = 2'048;
constexpr qint64 maximumEntryBytes = 128LL * 1024 * 1024;
constexpr qint64 maximumExpandedBytes = 512LL * 1024 * 1024;

QString valueTypeName(const QJsonValue &value)
{
    switch (value.type()) {
    case QJsonValue::Null: return QStringLiteral("null");
    case QJsonValue::Bool: return QStringLiteral("boolean");
    case QJsonValue::Double: return QStringLiteral("number");
    case QJsonValue::String: return QStringLiteral("string");
    case QJsonValue::Array: return QStringLiteral("array");
    case QJsonValue::Object: return QStringLiteral("object");
    case QJsonValue::Undefined: return QStringLiteral("missing value");
    }
    return QStringLiteral("unknown value");
}

bool optionalString(const QJsonObject &object, const QString &key,
                    QString &target, bool *present, QString &error)
{
    const QJsonValue value = object.value(key);
    if (value.isUndefined() || value.isNull()) {
        if (present)
            *present = false;
        return true;
    }
    if (!value.isString()) {
        error = QObject::tr("'%1' must be a string or null, not %2.")
                    .arg(key, valueTypeName(value));
        return false;
    }
    target = value.toString();
    if (present)
        *present = true;
    return true;
}

bool optionalInt(const QJsonObject &object, const QString &key,
                 int &target, bool &present, QString &error)
{
    const QJsonValue value = object.value(key);
    if (value.isUndefined() || value.isNull()) {
        present = false;
        return true;
    }
    if (!value.isDouble() || value.toDouble() < std::numeric_limits<int>::min()
        || value.toDouble() > std::numeric_limits<int>::max()) {
        error = QObject::tr("'%1' must be an integer or null.").arg(key);
        return false;
    }
    target = value.toInt();
    present = true;
    return true;
}

bool stringList(const QJsonObject &object, const QString &key,
                QStringList &target, QString &error)
{
    const QJsonValue value = object.value(key);
    if (value.isUndefined() || value.isNull())
        return true;
    if (!value.isArray()) {
        error = QObject::tr("'%1' must be an array.").arg(key);
        return false;
    }
    for (const auto &item : value.toArray()) {
        if (!item.isString()) {
            error = QObject::tr("Every '%1' entry must be a string.").arg(key);
            return false;
        }
        target.append(item.toString());
    }
    return true;
}

bool parseIngredient(const QJsonValue &value, ImportIngredientData &result,
                     QString &error)
{
    if (!value.isObject()) {
        error = QObject::tr("Every ingredient must be an object.");
        return false;
    }
    const QJsonObject object = value.toObject();
    if (!object.value(QStringLiteral("name")).isString()) {
        error = QObject::tr("Every ingredient requires a string 'name'.");
        return false;
    }
    result.name = object.value(QStringLiteral("name")).toString();
    const QJsonValue quantity = object.value(QStringLiteral("quantity"));
    if (!quantity.isUndefined() && !quantity.isNull() && !quantity.isDouble()) {
        error = QObject::tr("Ingredient '%1' has a non-numeric quantity.")
                    .arg(result.name);
        return false;
    }
    result.quantity = quantity.toDouble();
    if (!optionalString(object, QStringLiteral("unit"), result.unit, nullptr, error)
        || !optionalString(object, QStringLiteral("unit_abbreviation"),
                           result.unitAbbreviation, nullptr, error)
        || !optionalString(object, QStringLiteral("notes"), result.notes, nullptr, error)
        || !optionalString(object, QStringLiteral("sub_recipe_ref"),
                           result.subRecipeReference, nullptr, error)
        || !optionalString(object, QStringLiteral("sub_recipe_name"),
                           result.subRecipeName, nullptr, error)
        || !optionalInt(object, QStringLiteral("sub_recipe_servings"),
                        result.subRecipeServings, result.hasSubRecipeServings, error)) {
        return false;
    }
    const QJsonValue subRecipe = object.value(QStringLiteral("is_sub_recipe"));
    if (!subRecipe.isUndefined() && !subRecipe.isNull() && !subRecipe.isBool()) {
        error = QObject::tr("Ingredient '%1' has a non-boolean 'is_sub_recipe'.")
                    .arg(result.name);
        return false;
    }
    result.isSubRecipe = subRecipe.toBool();

    const QJsonValue master = object.value(QStringLiteral("master_ingredient"));
    if (!master.isUndefined() && !master.isNull()) {
        if (!master.isObject()) {
            error = QObject::tr("Ingredient '%1' has invalid master-ingredient data.")
                        .arg(result.name);
            return false;
        }
        const auto masterObject = master.toObject();
        if (!optionalString(masterObject, QStringLiteral("name"),
                            result.masterIngredient.name, nullptr, error)
            || !optionalString(masterObject, QStringLiteral("legacy_category"),
                               result.masterIngredient.legacyCategory, nullptr, error)
            || !stringList(masterObject, QStringLiteral("taxonomy"),
                           result.masterIngredient.taxonomyNames, error)) {
            return false;
        }
        result.hasMasterIngredient = true;
    }
    return true;
}

bool parseRecipe(const QJsonValue &value, const QString &sourcePath,
                 const QString &sourceLabel, int sourceIndex,
                 ImportRecipeData &result, QString &error)
{
    QJsonValue recipeValue = value;
    if (value.isObject() && value.toObject().contains(QStringLiteral("recipe")))
        recipeValue = value.toObject().value(QStringLiteral("recipe"));
    if (!recipeValue.isObject()) {
        error = QObject::tr("Recipe item %1 must be an object.").arg(sourceIndex + 1);
        return false;
    }
    const QJsonObject object = recipeValue.toObject();
    if (!object.value(QStringLiteral("name")).isString()
        || object.value(QStringLiteral("name")).toString().trimmed().isEmpty()) {
        error = QObject::tr("Recipe item %1 requires a non-empty string 'name'.")
                    .arg(sourceIndex + 1);
        return false;
    }
    result.name = object.value(QStringLiteral("name")).toString();
    result.sourcePath = sourcePath;
    result.sourceLabel = sourceLabel;
    result.sourceIndex = sourceIndex;
    for (const auto &key : {QStringLiteral("id"), QStringLiteral("external_id"),
                            QStringLiteral("source_id"), QStringLiteral("slug"),
                            QStringLiteral("ref"), QStringLiteral("import_ref")}) {
        const QJsonValue reference = object.value(key);
        if (!reference.isUndefined() && !reference.isNull())
            result.externalReferences.append(reference);
    }
    if (!optionalString(object, QStringLiteral("description"), result.description,
                        &result.hasDescription, error)
        || !optionalInt(object, QStringLiteral("prep_time_minutes"),
                        result.prepTimeMinutes, result.hasPrepTime, error)
        || !optionalInt(object, QStringLiteral("bake_time_minutes"),
                        result.bakeTimeMinutes, result.hasBakeTime, error)
        || !optionalInt(object, QStringLiteral("bake_temperature"),
                        result.bakeTemperature, result.hasBakeTemperature, error)
        || !optionalInt(object, QStringLiteral("servings"),
                        result.servings, result.hasServings, error)
        || !optionalString(object, QStringLiteral("difficulty"), result.difficulty,
                           &result.hasDifficulty, error)
        || !optionalString(object, QStringLiteral("yield_description"),
                           result.yieldDescription, &result.hasYieldDescription, error)
        || !optionalString(object, QStringLiteral("category_legacy"),
                           result.legacyCategory, nullptr, error)
        || !stringList(object, QStringLiteral("tags_legacy"),
                       result.legacyTags, error)) {
        return false;
    }

    const QJsonValue taxonomy = object.value(QStringLiteral("taxonomy"));
    if (!taxonomy.isUndefined() && !taxonomy.isNull()) {
        if (!taxonomy.isObject()) {
            error = QObject::tr("Recipe '%1' has invalid taxonomy data.").arg(result.name);
            return false;
        }
        if (!stringList(taxonomy.toObject(), QStringLiteral("categories"),
                        result.categories, error)
            || !stringList(taxonomy.toObject(), QStringLiteral("tags"),
                           result.tags, error)) {
            return false;
        }
    }

    const QJsonValue sources = object.value(QStringLiteral("sources"));
    if (!sources.isUndefined() && !sources.isNull()) {
        if (!sources.isArray()) {
            error = QObject::tr("Recipe '%1' has invalid sources.").arg(result.name);
            return false;
        }
        for (const auto &sourceValue : sources.toArray()) {
            if (!sourceValue.isObject()) {
                error = QObject::tr("Every source for '%1' must be an object.")
                            .arg(result.name);
                return false;
            }
            const auto sourceObject = sourceValue.toObject();
            ImportSourceData source;
            if (!optionalString(sourceObject, QStringLiteral("type"), source.type,
                                nullptr, error)
                || source.type.trimmed().isEmpty()
                || !optionalString(sourceObject, QStringLiteral("file"), source.file,
                                   nullptr, error)
                || !optionalString(sourceObject, QStringLiteral("url"), source.url,
                                   nullptr, error)
                || !optionalString(sourceObject, QStringLiteral("title"), source.title,
                                   nullptr, error)) {
                if (error.isEmpty())
                    error = QObject::tr("Every source for '%1' requires a type.")
                                .arg(result.name);
                return false;
            }
            result.sources.append(std::move(source));
        }
    }

    const QJsonValue media = object.value(QStringLiteral("media"));
    if (!media.isUndefined() && !media.isNull()) {
        if (!media.isArray()) {
            error = QObject::tr("Recipe '%1' has invalid media.").arg(result.name);
            return false;
        }
        for (const auto &mediaValue : media.toArray()) {
            if (!mediaValue.isObject()) {
                error = QObject::tr("Every media entry for '%1' must be an object.")
                            .arg(result.name);
                return false;
            }
            const auto mediaObject = mediaValue.toObject();
            ImportMediaData item;
            if (!optionalString(mediaObject, QStringLiteral("type"), item.type,
                                nullptr, error)
                || !optionalString(mediaObject, QStringLiteral("file"), item.file,
                                   nullptr, error)
                || !optionalString(mediaObject, QStringLiteral("description"),
                                   item.description, nullptr, error)
                || item.type.trimmed().isEmpty() || item.file.trimmed().isEmpty()) {
                if (error.isEmpty())
                    error = QObject::tr("Every media entry for '%1' requires type and file.")
                                .arg(result.name);
                return false;
            }
            result.media.append(std::move(item));
        }
    }

    const QJsonValue sets = object.value(QStringLiteral("ingredient_sets"));
    if (!sets.isUndefined() && !sets.isNull()) {
        if (!sets.isArray()) {
            error = QObject::tr("Recipe '%1' has invalid ingredient sets.").arg(result.name);
            return false;
        }
        for (const auto &setValue : sets.toArray()) {
            if (!setValue.isObject()) {
                error = QObject::tr("Every ingredient set for '%1' must be an object.")
                            .arg(result.name);
                return false;
            }
            const auto setObject = setValue.toObject();
            ImportIngredientSetData set;
            if (!optionalString(setObject, QStringLiteral("name"), set.name,
                                nullptr, error)) {
                return false;
            }
            const QJsonValue ingredients = setObject.value(QStringLiteral("ingredients"));
            if (!ingredients.isUndefined() && !ingredients.isNull()) {
                if (!ingredients.isArray()) {
                    error = QObject::tr("Ingredients in '%1' must be an array.")
                                .arg(result.name);
                    return false;
                }
                for (const auto &ingredientValue : ingredients.toArray()) {
                    ImportIngredientData ingredient;
                    if (!parseIngredient(ingredientValue, ingredient, error))
                        return false;
                    set.ingredients.append(std::move(ingredient));
                }
            }
            result.ingredientSets.append(std::move(set));
        }
    }

    const QJsonValue instructions = object.value(QStringLiteral("instructions"));
    if (!instructions.isUndefined() && !instructions.isNull()) {
        if (!instructions.isArray()) {
            error = QObject::tr("Recipe '%1' has invalid instructions.").arg(result.name);
            return false;
        }
        for (const auto &instructionValue : instructions.toArray()) {
            if (!instructionValue.isObject()) {
                error = QObject::tr("Every instruction for '%1' must be an object.")
                            .arg(result.name);
                return false;
            }
            const auto instructionObject = instructionValue.toObject();
            ImportInstructionData instruction;
            if (!optionalString(instructionObject, QStringLiteral("description"),
                                instruction.description, nullptr, error)
                || instruction.description.trimmed().isEmpty()
                || !optionalInt(instructionObject, QStringLiteral("step_number"),
                                instruction.stepNumber,
                                instruction.hasStepNumber, error)
                || !optionalInt(instructionObject, QStringLiteral("duration_minutes"),
                                instruction.durationMinutes,
                                instruction.hasDuration, error)) {
                if (error.isEmpty())
                    error = QObject::tr("Every instruction for '%1' requires a description.")
                                .arg(result.name);
                return false;
            }
            result.instructions.append(std::move(instruction));
        }
    }
    return true;
}

QList<QJsonValue> splitRoot(const QJsonDocument &document, QString &error)
{
    if (document.isArray()) {
        QList<QJsonValue> values;
        for (const auto &value : document.array())
            values.append(value);
        return values;
    }
    if (!document.isObject()) {
        error = QObject::tr("Import JSON root must be an object or array.");
        return {};
    }
    QJsonObject object = document.object();
    if (!object.contains(QStringLiteral("recipes")))
        return {object};
    const QJsonValue recipes = object.value(QStringLiteral("recipes"));
    if (!recipes.isArray()) {
        error = QObject::tr("The import 'recipes' value must be an array.");
        return {};
    }
    QList<QJsonValue> values;
    for (const auto &value : recipes.toArray())
        values.append(value);
    return values;
}

QList<ImportRecipeData> parseManifest(const QString &path,
                                      const QString &sourceLabel,
                                      int &nextIndex, QString &error)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        error = QObject::tr("Could not read import file %1: %2")
                    .arg(path, file.errorString());
        return {};
    }
    QByteArray bytes = file.readAll();
    if (bytes.startsWith("\xEF\xBB\xBF"))
        bytes.remove(0, 3);

    QList<QJsonValue> values;
    if (QFileInfo(path).suffix().compare(QStringLiteral("jsonl"),
                                         Qt::CaseInsensitive) == 0) {
        const QList<QByteArray> lines = bytes.split('\n');
        for (int line = 0; line < lines.size(); ++line) {
            const QByteArray trimmed = lines.at(line).trimmed();
            if (trimmed.isEmpty())
                continue;
            QJsonParseError parseError;
            const QJsonDocument document = QJsonDocument::fromJson(trimmed, &parseError);
            if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
                error = QObject::tr("Invalid JSON on line %1: %2")
                            .arg(line + 1).arg(parseError.errorString());
                return {};
            }
            values.append(document.object());
        }
    } else {
        QJsonParseError parseError;
        const QJsonDocument document = QJsonDocument::fromJson(bytes, &parseError);
        if (parseError.error != QJsonParseError::NoError) {
            error = QObject::tr("Invalid JSON in %1: %2")
                        .arg(path, parseError.errorString());
            return {};
        }
        values = splitRoot(document, error);
        if (!error.isEmpty())
            return {};
    }

    QList<ImportRecipeData> recipes;
    for (const auto &value : values) {
        ImportRecipeData recipe;
        if (!parseRecipe(value, path, sourceLabel, nextIndex, recipe, error))
            return {};
        ++nextIndex;
        recipes.append(std::move(recipe));
    }
    return recipes;
}

QHash<QString, ImportUnitRule> defaultAliases()
{
    QHash<QString, ImportUnitRule> result;
    const QList<QPair<QString, QString>> values{
        {"count", "pc"}, {"piece", "pc"}, {"pieces", "pc"},
        {"pcs", "pc"}, {"item", "pc"}, {"items", "pc"},
        {"stick", "pc"}, {"sticks", "pc"}, {"gram", "g"},
        {"grams", "g"}, {"kilogram", "kg"}, {"kilograms", "kg"},
        {"milligram", "mg"}, {"milligrams", "mg"}, {"ounce", "oz"},
        {"ounces", "oz"}, {"pound", "lb"}, {"pounds", "lb"},
        {"liter", "l"}, {"litre", "l"}, {"liters", "l"},
        {"litres", "l"}, {"tablespoon", "tbsp"},
        {"tablespoons", "tbsp"}, {"tbl", "tbsp"},
        {"teaspoon", "tsp"}, {"teaspoons", "tsp"},
        {"deciliter", "dl"}, {"decilitre", "dl"},
        {"floz", "fl oz"}, {"fluidounce", "fl oz"},
        {"fluidounces", "fl oz"}, {"cups", "cup"},
    };
    for (const auto &[alias, abbreviation] : values)
        result.insert(importUnitKey(alias), {abbreviation, 1.0});
    return result;
}

ImportUnitMapping loadUnitMapping(const QString &manifestPath, QString &error)
{
    ImportUnitMapping mapping;
    mapping.aliases = defaultAliases();
    QDir directory = QFileInfo(manifestPath).absoluteDir();
    QString mappingPath;
    for (int level = 0; level < 3; ++level) {
        const QString candidate = directory.filePath(QStringLiteral("unit-mapping.json"));
        if (QFileInfo::exists(candidate)) {
            mappingPath = candidate;
            break;
        }
        if (!directory.cdUp())
            break;
    }
    if (mappingPath.isEmpty())
        return mapping;

    QFile file(mappingPath);
    if (!file.open(QIODevice::ReadOnly)) {
        error = QObject::tr("Could not read unit mapping %1: %2")
                    .arg(mappingPath, file.errorString());
        return {};
    }
    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(file.readAll(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject()
        || !document.object().value(QStringLiteral("aliases")).isObject()) {
        error = QObject::tr("Invalid unit mapping %1: expected an aliases object.")
                    .arg(mappingPath);
        return {};
    }
    const QJsonObject aliases = document.object().value(QStringLiteral("aliases")).toObject();
    for (auto iterator = aliases.constBegin(); iterator != aliases.constEnd(); ++iterator) {
        ImportUnitRule rule;
        if (iterator.value().isString()) {
            rule.abbreviation = iterator.value().toString();
        } else if (iterator.value().isObject()) {
            const auto object = iterator.value().toObject();
            if (!object.value(QStringLiteral("to")).isString()) {
                error = QObject::tr("Unit alias '%1' requires a string 'to' value.")
                            .arg(iterator.key());
                return {};
            }
            rule.abbreviation = object.value(QStringLiteral("to")).toString();
            const QJsonValue multiplier = object.value(QStringLiteral("multiplier"));
            if (!multiplier.isUndefined() && !multiplier.isDouble()) {
                error = QObject::tr("Unit alias '%1' has an invalid multiplier.")
                            .arg(iterator.key());
                return {};
            }
            rule.multiplier = multiplier.isUndefined() ? 1.0 : multiplier.toDouble();
        } else {
            error = QObject::tr("Unit alias '%1' must be a string or object.")
                        .arg(iterator.key());
            return {};
        }
        if (rule.abbreviation.trimmed().isEmpty()) {
            error = QObject::tr("Unit alias '%1' maps to an empty unit.")
                        .arg(iterator.key());
            return {};
        }
        mapping.aliases.insert(importUnitKey(iterator.key()), rule);
    }
    mapping.sourcePath = mappingPath;
    return mapping;
}

bool safeArchivePath(const QString &entryPath, QString &normalized)
{
    normalized = QDir::fromNativeSeparators(entryPath);
    if (normalized.isEmpty() || QDir::isAbsolutePath(normalized)
        || normalized.startsWith('/') || normalized.contains(':')) {
        return false;
    }
    const QStringList components = normalized.split('/', Qt::SkipEmptyParts);
    if (components.isEmpty())
        return false;
    for (const auto &component : components) {
        if (component == QStringLiteral(".") || component == QStringLiteral(".."))
            return false;
    }
    normalized = components.join('/');
    return true;
}

QStringList collectFiles(const QString &root)
{
    QStringList result;
    QDirIterator iterator(root, QDir::Files | QDir::NoDotAndDotDot,
                          QDirIterator::Subdirectories);
    while (iterator.hasNext())
        result.append(QDir::cleanPath(iterator.next()));
    result.sort(Qt::CaseInsensitive);
    return result;
}

QStringList selectManifests(const QString &root, QString &error)
{
    const QStringList files = collectFiles(root);
    for (const QString &aggregate : {QStringLiteral("recipes.jsonl"),
                                     QStringLiteral("recipes.json")}) {
        QStringList matches;
        for (const QString &file : files) {
            if (QFileInfo(file).fileName().compare(aggregate, Qt::CaseInsensitive) == 0)
                matches.append(file);
        }
        if (matches.size() == 1)
            return matches;
        if (matches.size() > 1) {
            error = QObject::tr("ZIP import contains multiple %1 manifests.").arg(aggregate);
            return {};
        }
    }

    QStringList recipeFiles;
    for (const QString &file : files) {
        const QString relative = QDir(root).relativeFilePath(file);
        const QStringList parts = QDir::fromNativeSeparators(relative).split('/');
        const bool inRecipesDirectory = std::any_of(parts.cbegin(), parts.cend(),
            [](const QString &part) {
                return part.compare(QStringLiteral("recipes"), Qt::CaseInsensitive) == 0;
            });
        if (inRecipesDirectory
            && QFileInfo(file).suffix().compare(QStringLiteral("json"),
                                                Qt::CaseInsensitive) == 0) {
            recipeFiles.append(file);
        }
    }
    if (!recipeFiles.isEmpty())
        return recipeFiles;

    QStringList jsonFiles;
    for (const QString &file : files) {
        if (QFileInfo(file).suffix().compare(QStringLiteral("json"),
                                             Qt::CaseInsensitive) == 0
            && QFileInfo(file).fileName().compare(QStringLiteral("unit-mapping.json"),
                                                  Qt::CaseInsensitive) != 0) {
            jsonFiles.append(file);
        }
    }
    if (jsonFiles.size() == 1)
        return jsonFiles;
    error = jsonFiles.isEmpty()
        ? QObject::tr("ZIP import contains no recipe JSON or JSONL manifest.")
        : QObject::tr("ZIP import has multiple JSON files but no recipes manifest or recipes folder.");
    return {};
}

ImportLoadResult loadZip(const QString &path, const QString &displayPath)
{
    QZipReader archive(path);
    if (!archive.exists() || !archive.isReadable() || archive.status() != QZipReader::NoError)
        return {{}, QObject::tr("Invalid or unreadable ZIP import archive: %1").arg(displayPath)};
    const auto entries = archive.fileInfoList();
    if (entries.size() > maximumArchiveEntries) {
        return {{}, QObject::tr("ZIP import contains %1 entries; the limit is %2.")
                        .arg(entries.size()).arg(maximumArchiveEntries)};
    }

    auto workspace = QSharedPointer<QTemporaryDir>::create();
    if (!workspace->isValid())
        return {{}, QObject::tr("Could not create the import workspace.")};
    QSet<QString> extractedPaths;
    qint64 totalBytes = 0;
    for (const auto &entry : entries) {
        QString relative;
        if (!safeArchivePath(entry.filePath, relative))
            return {{}, QObject::tr("Unsafe ZIP path: %1").arg(entry.filePath)};
        if (entry.isSymLink || (!entry.isDir && !entry.isFile))
            return {{}, QObject::tr("ZIP links and special files are not supported: %1")
                            .arg(entry.filePath)};
        if (entry.size < 0 || entry.size > maximumEntryBytes)
            return {{}, QObject::tr("ZIP entry is larger than 128 MiB: %1")
                            .arg(entry.filePath)};
        if (totalBytes > maximumExpandedBytes - entry.size)
            return {{}, QObject::tr("ZIP expanded content exceeds the 512 MiB limit.")};
        totalBytes += entry.size;
        const QString key = relative.toCaseFolded();
        if (extractedPaths.contains(key))
            return {{}, QObject::tr("ZIP contains a duplicate path: %1").arg(relative)};
        extractedPaths.insert(key);

        const QString outputPath = QDir(workspace->path()).filePath(relative);
        if (entry.isDir) {
            if (entry.size != 0)
                return {{}, QObject::tr("ZIP directory unexpectedly contains data: %1")
                                .arg(entry.filePath)};
            if (!QDir().mkpath(outputPath))
                return {{}, QObject::tr("Could not create ZIP directory: %1").arg(relative)};
            continue;
        }
        if (!QDir().mkpath(QFileInfo(outputPath).absolutePath()))
            return {{}, QObject::tr("Could not create ZIP output directory for %1").arg(relative)};
        const QByteArray bytes = archive.fileData(entry.filePath);
        if (archive.status() != QZipReader::NoError || bytes.size() != entry.size)
            return {{}, QObject::tr("ZIP entry size changed while extracting: %1")
                            .arg(entry.filePath)};
        QSaveFile output(outputPath);
        if (!output.open(QIODevice::WriteOnly) || output.write(bytes) != bytes.size()
            || !output.commit()) {
            return {{}, QObject::tr("Could not extract ZIP entry: %1").arg(entry.filePath)};
        }
    }
    archive.close();

    QString error;
    const QStringList manifests = selectManifests(workspace->path(), error);
    if (!error.isEmpty())
        return {{}, error};
    auto prepared = QSharedPointer<PreparedImportData>::create();
    prepared->workspace = workspace;
    prepared->displayPath = displayPath;
    int nextIndex = 0;
    for (const QString &manifest : manifests) {
        const QString relative = QDir(workspace->path()).relativeFilePath(manifest);
        const QString label = QStringLiteral("%1!/%2")
                                  .arg(displayPath, QDir::fromNativeSeparators(relative));
        const auto recipes = parseManifest(manifest, label, nextIndex, error);
        if (!error.isEmpty())
            return {{}, error};
        prepared->recipes.append(recipes);
    }
    if (prepared->recipes.isEmpty())
        return {{}, QObject::tr("ZIP import does not contain any recipes.")};
    prepared->unitMapping = loadUnitMapping(manifests.first(), error);
    if (!error.isEmpty())
        return {{}, error};
    return {prepared, {}};
}
}

ImportLoadResult ImportBundleLoader::load(const QString &path,
                                          const QString &displayPath)
{
    const QString shownPath = displayPath.isEmpty() ? path : displayPath;
    QFile probe(path);
    if (!probe.open(QIODevice::ReadOnly)) {
        return {{}, QObject::tr("Could not read import file %1: %2")
                        .arg(shownPath, probe.errorString())};
    }
    const QByteArray prefix = probe.read(4);
    probe.close();
    const bool zip = QFileInfo(path).suffix().compare(QStringLiteral("zip"),
                                                       Qt::CaseInsensitive) == 0
        || prefix.startsWith("PK");
    if (zip)
        return loadZip(path, shownPath);

    QString error;
    auto prepared = QSharedPointer<PreparedImportData>::create();
    prepared->displayPath = shownPath;
    int nextIndex = 0;
    prepared->recipes = parseManifest(path, shownPath, nextIndex, error);
    if (!error.isEmpty())
        return {{}, error};
    if (prepared->recipes.isEmpty())
        return {{}, QObject::tr("Import does not contain any recipes.")};
    prepared->unitMapping = loadUnitMapping(path, error);
    if (!error.isEmpty())
        return {{}, error};
    return {prepared, {}};
}
