// SPDX-License-Identifier: GPL-3.0-only

#include "shopping_list_controller.h"

#include <QSet>
#include <QRegularExpression>

#include <algorithm>
#include <cmath>

ShoppingListController::ShoppingListController(QObject *parent)
    : QObject(parent)
{
}

QVariantList ShoppingListController::recipeItems() const
{
    QVariantList rows;
    rows.reserve(m_recipes.size());
    for (const auto &recipe : m_recipes) {
        QVariantMap row;
        row.insert(QStringLiteral("recipeId"), recipe.id);
        row.insert(QStringLiteral("name"), recipe.name);
        row.insert(QStringLiteral("selected"),
                   m_selectedQuantities.contains(recipe.id));
        row.insert(QStringLiteral("quantity"),
                   m_selectedQuantities.value(recipe.id, 1));

        QStringList meta;
        if (recipe.servings > 0)
            meta.append(tr("%1 servings").arg(recipe.servings));
        if (!recipe.category.isEmpty())
            meta.append(recipe.category);
        row.insert(QStringLiteral("meta"), meta.join(QStringLiteral(" / ")));
        rows.append(row);
    }
    return rows;
}

QVariantList ShoppingListController::ingredientItems() const
{
    QList<int> indices;
    indices.reserve(m_ingredients.size());
    for (int index = 0; index < m_ingredients.size(); ++index)
        indices.append(index);

    auto categoryFor = [this](int index) {
        const QString category = m_ingredients.at(index).category.trimmed();
        return category.isEmpty() ? tr("Other") : category;
    };
    std::sort(indices.begin(), indices.end(), [this, &categoryFor](int left, int right) {
        const int categoryOrder = QString::localeAwareCompare(
            categoryFor(left), categoryFor(right));
        if (categoryOrder != 0)
            return categoryOrder < 0;
        return QString::localeAwareCompare(m_ingredients.at(left).name,
                                           m_ingredients.at(right).name) < 0;
    });

    QHash<QString, int> categoryCounts;
    for (int index : indices)
        ++categoryCounts[categoryFor(index)];

    QVariantList rows;
    QString previousCategory;
    for (int index : indices) {
        const auto &ingredient = m_ingredients.at(index);
        const QString category = categoryFor(index);
        QVariantMap row;
        row.insert(QStringLiteral("itemIndex"), index);
        row.insert(QStringLiteral("name"), ingredient.name);
        row.insert(QStringLiteral("quantity"),
                   formatQuantity(ingredient.totalQuantity));
        row.insert(QStringLiteral("unit"), ingredient.unit);
        row.insert(QStringLiteral("category"), category);
        row.insert(QStringLiteral("showCategory"), category != previousCategory);
        row.insert(QStringLiteral("categoryCount"), categoryCounts.value(category));
        row.insert(QStringLiteral("sources"),
                   ingredient.sourceRecipes.join(QStringLiteral(" > ")));
        row.insert(QStringLiteral("checked"), ingredient.isChecked);
        rows.append(row);
        previousCategory = category;
    }
    return rows;
}

QString ShoppingListController::listName() const { return m_listName; }
bool ShoppingListController::loading() const { return m_loading; }
bool ShoppingListController::hasError() const { return !m_errorMessage.isEmpty(); }
QString ShoppingListController::errorMessage() const { return m_errorMessage; }
bool ShoppingListController::hasResults() const { return m_hasResults; }
int ShoppingListController::selectedRecipeCount() const
{
    return m_selectedQuantities.size();
}
int ShoppingListController::ingredientCount() const { return m_ingredients.size(); }

int ShoppingListController::checkedCount() const
{
    return static_cast<int>(std::count_if(
        m_ingredients.cbegin(), m_ingredients.cend(),
        [](const ConsolidatedIngredientData &item) { return item.isChecked; }));
}

int ShoppingListController::categoryCount() const
{
    QSet<QString> categories;
    for (const auto &ingredient : m_ingredients) {
        const QString category = ingredient.category.trimmed();
        categories.insert(category.isEmpty() ? tr("Other") : category);
    }
    return categories.size();
}

void ShoppingListController::toggleRecipe(qint64 recipeId)
{
    if (recipeId <= 0)
        return;
    if (m_selectedQuantities.contains(recipeId))
        m_selectedQuantities.remove(recipeId);
    else
        m_selectedQuantities.insert(recipeId, 1);
    invalidateGeneratedList();
    emit changed();
}

void ShoppingListController::setRecipeQuantity(qint64 recipeId, int quantity)
{
    if (!m_selectedQuantities.contains(recipeId))
        return;
    const int bounded = std::clamp(quantity, 1, 99);
    if (m_selectedQuantities.value(recipeId) == bounded)
        return;
    m_selectedQuantities.insert(recipeId, bounded);
    invalidateGeneratedList();
    emit changed();
}

void ShoppingListController::generate()
{
    if (m_selectedQuantities.isEmpty()) {
        m_errorMessage = tr("Select at least one recipe first.");
        emit changed();
        return;
    }

    QList<ShoppingRecipeRequestData> requests;
    for (const auto &recipe : m_recipes) {
        if (!m_selectedQuantities.contains(recipe.id))
            continue;
        requests.append(ShoppingRecipeRequestData{
            recipe.id,
            m_selectedQuantities.value(recipe.id),
            0,
        });
    }
    m_loading = true;
    m_errorMessage.clear();
    emit changed();
    emit generateRequested(requests, m_listName);
}

void ShoppingListController::toggleIngredientChecked(int itemIndex)
{
    if (itemIndex < 0 || itemIndex >= m_ingredients.size())
        return;
    m_ingredients[itemIndex].isChecked = !m_ingredients.at(itemIndex).isChecked;
    emit changed();
}

void ShoppingListController::checkAll()
{
    for (auto &ingredient : m_ingredients)
        ingredient.isChecked = true;
    emit changed();
}

void ShoppingListController::uncheckAll()
{
    for (auto &ingredient : m_ingredients)
        ingredient.isChecked = false;
    emit changed();
}

void ShoppingListController::clear()
{
    m_selectedQuantities.clear();
    m_generatedRecipes.clear();
    m_ingredients.clear();
    m_errorMessage.clear();
    m_loading = false;
    m_hasResults = false;
    emit changed();
}

void ShoppingListController::setRecipes(const QList<RecipeSummaryData> &recipes)
{
    m_recipes = recipes;
    QSet<qint64> available;
    for (const auto &recipe : recipes)
        available.insert(recipe.id);
    for (auto it = m_selectedQuantities.begin(); it != m_selectedQuantities.end();) {
        if (!available.contains(it.key()))
            it = m_selectedQuantities.erase(it);
        else
            ++it;
    }
    emit changed();
}

void ShoppingListController::setShoppingList(const ShoppingListData &shoppingList)
{
    m_generatedRecipes = shoppingList.recipes;
    m_ingredients = shoppingList.ingredients;
    m_loading = false;
    m_hasResults = true;
    m_errorMessage.clear();
    emit changed();
}

void ShoppingListController::setLoadError(const QString &message)
{
    m_loading = false;
    m_errorMessage = message;
    emit changed();
}

void ShoppingListController::setListName(const QString &name)
{
    const QString normalized = name.trimmed();
    if (normalized.isEmpty() || normalized == m_listName)
        return;
    m_listName = normalized;
    invalidateGeneratedList();
    emit changed();
}

void ShoppingListController::invalidateGeneratedList()
{
    m_generatedRecipes.clear();
    m_ingredients.clear();
    m_errorMessage.clear();
    m_loading = false;
    m_hasResults = false;
}

QString ShoppingListController::formatQuantity(double value)
{
    if (std::abs(value - std::round(value)) < 0.0001)
        return QString::number(static_cast<qint64>(std::llround(value)));
    return QString::number(value, 'f', 2).remove(QRegularExpression(
        QStringLiteral("0+$"))).remove(QRegularExpression(QStringLiteral("\\.$")));
}
