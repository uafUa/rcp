// SPDX-License-Identifier: GPL-3.0-only

#include "recipe_list_model.h"

#include <QBuffer>
#include <QImageReader>
#include <QSet>

#include <algorithm>

namespace {
constexpr int stressRowTarget = 420;
}

RecipeListModel::RecipeListModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int RecipeListModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_visibleItems.size();
}

QVariant RecipeListModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_visibleItems.size())
        return {};

    const auto &visible = m_visibleItems.at(index.row());
    const auto &item = m_sourceItems.at(visible.sourceIndex);
    const auto &recipe = item.recipe;

    switch (role) {
    case IdRole:
        return recipe.id;
    case NameRole:
        return recipe.name;
    case CategoryRole:
        return recipe.category;
    case DifficultyRole:
        return recipe.difficulty;
    case TagsRole:
        return recipe.tags;
    case MetaRole: {
        QStringList details;
        if (recipe.totalTimeMinutes > 0)
            details.append(tr("%1 min").arg(recipe.totalTimeMinutes));
        if (recipe.servings > 0)
            details.append(tr("%1 servings").arg(recipe.servings));
        if (visible.copyIndex > 0)
            details.append(tr("stress copy %1").arg(visible.copyIndex + 1));
        return details.join(QStringLiteral("  /  "));
    }
    case ThumbnailSourceRole:
        return item.thumbnailSource;
    case HasPhotoRole:
        return recipe.primaryPhotoId > 0;
    default:
        return {};
    }
}

QHash<int, QByteArray> RecipeListModel::roleNames() const
{
    return {
        {IdRole, "recipeId"},
        {NameRole, "name"},
        {CategoryRole, "category"},
        {DifficultyRole, "difficulty"},
        {TagsRole, "tags"},
        {MetaRole, "meta"},
        {ThumbnailSourceRole, "thumbnailSource"},
        {HasPhotoRole, "hasPhoto"},
    };
}

QStringList RecipeListModel::categories() const
{
    return m_categories;
}

QStringList RecipeListModel::difficulties() const
{
    return m_difficulties;
}

int RecipeListModel::sourceCount() const
{
    return m_sourceItems.size();
}

int RecipeListModel::visibleCount() const
{
    return m_visibleItems.size();
}

void RecipeListModel::setRecipes(const QList<RecipeSummaryData> &recipes)
{
    QSet<QString> categories;
    QSet<QString> difficulties;

    beginResetModel();
    m_sourceItems.clear();
    m_sourceItems.reserve(recipes.size());
    for (const auto &recipe : recipes) {
        m_sourceItems.append({recipe, {}});
        if (!recipe.category.trimmed().isEmpty())
            categories.insert(recipe.category.trimmed());
        if (!recipe.difficulty.trimmed().isEmpty())
            difficulties.insert(recipe.difficulty.trimmed());
    }

    m_categories = categories.values();
    m_difficulties = difficulties.values();
    m_categories.sort(Qt::CaseInsensitive);
    m_difficulties.sort(Qt::CaseInsensitive);
    m_categories.prepend(tr("All categories"));
    m_difficulties.prepend(tr("All difficulties"));

    m_visibleItems.clear();
    QVector<int> matches;
    for (int i = 0; i < m_sourceItems.size(); ++i) {
        if (this->matches(m_sourceItems.at(i)))
            matches.append(i);
    }
    const int matchCount = static_cast<int>(matches.size());
    const int target = m_stressMode ? stressRowTarget : matchCount;
    for (int row = 0; row < target && !matches.isEmpty(); ++row)
        m_visibleItems.append({matches.at(row % matchCount), row / matchCount});
    endResetModel();

    emit filterOptionsChanged();
    emit countsChanged();
}

void RecipeListModel::updateThumbnail(qint64 photoId, const QByteArray &bytes)
{
    const QString source = dataUrlForImage(bytes);
    bool changed = false;
    for (auto &item : m_sourceItems) {
        if (item.recipe.primaryPhotoId == photoId) {
            item.thumbnailSource = source;
            changed = true;
        }
    }

    if (changed && !m_visibleItems.isEmpty()) {
        emit dataChanged(index(0), index(m_visibleItems.size() - 1),
                         {ThumbnailSourceRole});
    }
}

void RecipeListModel::setQuery(const QString &query)
{
    const QString normalized = query.trimmed();
    if (m_query == normalized)
        return;
    m_query = normalized;
    rebuildVisibleItems();
}

void RecipeListModel::setCategory(const QString &category)
{
    const QString normalized = category.startsWith(QStringLiteral("All "))
        ? QString() : category.trimmed();
    if (m_category == normalized)
        return;
    m_category = normalized;
    rebuildVisibleItems();
}

void RecipeListModel::setDifficulty(const QString &difficulty)
{
    const QString normalized = difficulty.startsWith(QStringLiteral("All "))
        ? QString() : difficulty.trimmed();
    if (m_difficulty == normalized)
        return;
    m_difficulty = normalized;
    rebuildVisibleItems();
}

void RecipeListModel::setStressMode(bool enabled)
{
    if (m_stressMode == enabled)
        return;
    m_stressMode = enabled;
    rebuildVisibleItems();
}

bool RecipeListModel::matches(const SourceItem &item) const
{
    const auto &recipe = item.recipe;
    if (!m_category.isEmpty()
        && recipe.category.compare(m_category, Qt::CaseInsensitive) != 0) {
        return false;
    }
    if (!m_difficulty.isEmpty()
        && recipe.difficulty.compare(m_difficulty, Qt::CaseInsensitive) != 0) {
        return false;
    }
    if (m_query.isEmpty())
        return true;

    if (recipe.name.contains(m_query, Qt::CaseInsensitive)
        || recipe.category.contains(m_query, Qt::CaseInsensitive)
        || recipe.difficulty.contains(m_query, Qt::CaseInsensitive)) {
        return true;
    }
    return std::any_of(recipe.tags.cbegin(), recipe.tags.cend(), [this](const QString &tag) {
        return tag.contains(m_query, Qt::CaseInsensitive);
    });
}

void RecipeListModel::rebuildVisibleItems()
{
    beginResetModel();
    m_visibleItems.clear();

    QVector<int> matches;
    for (int i = 0; i < m_sourceItems.size(); ++i) {
        if (this->matches(m_sourceItems.at(i)))
            matches.append(i);
    }
    const int matchCount = static_cast<int>(matches.size());
    const int target = m_stressMode && !matches.isEmpty() ? stressRowTarget : matchCount;
    for (int row = 0; row < target; ++row)
        m_visibleItems.append({matches.at(row % matchCount), row / matchCount});
    endResetModel();
    emit countsChanged();
}

QString RecipeListModel::dataUrlForImage(const QByteArray &bytes)
{
    QByteArray format = "jpeg";
    QBuffer buffer;
    buffer.setData(bytes);
    if (buffer.open(QIODevice::ReadOnly)) {
        QImageReader reader(&buffer);
        const QByteArray detected = reader.format();
        if (!detected.isEmpty())
            format = detected.toLower();
    }
    return QStringLiteral("data:image/%1;base64,%2")
        .arg(QString::fromLatin1(format), QString::fromLatin1(bytes.toBase64()));
}
