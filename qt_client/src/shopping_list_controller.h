// SPDX-License-Identifier: GPL-3.0-only

#pragma once

#include "recipe_types.h"

#include <QHash>
#include <QObject>
#include <QVariantList>
#include <QtQmlIntegration/qqmlintegration.h>

class ShoppingListController : public QObject
{
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QVariantList recipeItems READ recipeItems NOTIFY changed)
    Q_PROPERTY(QVariantList ingredientItems READ ingredientItems NOTIFY changed)
    Q_PROPERTY(QString listName READ listName WRITE setListName NOTIFY changed)
    Q_PROPERTY(bool loading READ loading NOTIFY changed)
    Q_PROPERTY(bool hasError READ hasError NOTIFY changed)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY changed)
    Q_PROPERTY(bool hasResults READ hasResults NOTIFY changed)
    Q_PROPERTY(int selectedRecipeCount READ selectedRecipeCount NOTIFY changed)
    Q_PROPERTY(int ingredientCount READ ingredientCount NOTIFY changed)
    Q_PROPERTY(int checkedCount READ checkedCount NOTIFY changed)
    Q_PROPERTY(int categoryCount READ categoryCount NOTIFY changed)

public:
    explicit ShoppingListController(QObject *parent = nullptr);

    QVariantList recipeItems() const;
    QVariantList ingredientItems() const;
    QString listName() const;
    bool loading() const;
    bool hasError() const;
    QString errorMessage() const;
    bool hasResults() const;
    int selectedRecipeCount() const;
    int ingredientCount() const;
    int checkedCount() const;
    int categoryCount() const;

    Q_INVOKABLE void toggleRecipe(qint64 recipeId);
    Q_INVOKABLE void setRecipeQuantity(qint64 recipeId, int quantity);
    Q_INVOKABLE void generate();
    Q_INVOKABLE void toggleIngredientChecked(int itemIndex);
    Q_INVOKABLE void checkAll();
    Q_INVOKABLE void uncheckAll();
    Q_INVOKABLE void clear();

    void setRecipes(const QList<RecipeSummaryData> &recipes);
    void setShoppingList(const ShoppingListData &shoppingList);
    void setLoadError(const QString &message);
    void setListName(const QString &name);

signals:
    void changed();
    void generateRequested(const QList<ShoppingRecipeRequestData> &recipes,
                           const QString &listName);

private:
    void invalidateGeneratedList();
    static QString formatQuantity(double value);

    QList<RecipeSummaryData> m_recipes;
    QHash<qint64, int> m_selectedQuantities;
    QList<ShoppingListRecipeData> m_generatedRecipes;
    QList<ConsolidatedIngredientData> m_ingredients;
    QString m_listName = QStringLiteral("My Shopping List");
    QString m_errorMessage;
    bool m_loading = false;
    bool m_hasResults = false;
};
