// SPDX-License-Identifier: GPL-3.0-only

#include "taxonomy_controller.h"

#include <QVariantMap>

TaxonomyController::TaxonomyController(QObject *parent)
    : QObject(parent)
{
}

QString TaxonomyController::type() const { return m_type; }

QString TaxonomyController::title() const
{
    if (m_type == QStringLiteral("ingredient-taxonomies"))
        return tr("Ingredient taxonomies");
    if (m_type == QStringLiteral("tags"))
        return tr("Tags");
    return tr("Categories");
}

QVariantList TaxonomyController::items() const
{
    QVariantList rows;
    appendRows(nodesFor(currentKind()), 0, rows);
    return rows;
}

bool TaxonomyController::loading() const { return m_loading; }
bool TaxonomyController::busy() const { return m_busy; }
bool TaxonomyController::hasError() const { return !m_errorMessage.isEmpty(); }
QString TaxonomyController::errorMessage() const { return m_errorMessage; }
QString TaxonomyController::statusMessage() const { return m_statusMessage; }
int TaxonomyController::nodeCount() const
{
    return recursiveCount(nodesFor(currentKind()));
}

void TaxonomyController::showType(const QString &type)
{
    const QString normalized = normalizedType(type);
    if (normalized.isEmpty())
        return;
    const bool changedType = normalized != m_type;
    m_type = normalized;
    if (changedType) {
        m_errorMessage.clear();
        m_statusMessage.clear();
    }
    if (!loadedFor(currentKind())) {
        requestCurrentType();
        return;
    }
    m_loading = false;
    emit changed();
}

void TaxonomyController::reload()
{
    loadedFor(currentKind()) = false;
    requestCurrentType();
}

void TaxonomyController::toggleExpanded(qint64 id)
{
    if (m_collapsedIds.contains(id))
        m_collapsedIds.remove(id);
    else
        m_collapsedIds.insert(id);
    emit changed();
}

void TaxonomyController::createNode(const QString &name,
                                    const QString &description,
                                    qint64 parentId)
{
    const QString normalizedName = name.trimmed();
    if (normalizedName.isEmpty()) {
        m_errorMessage = tr("A taxonomy name is required.");
        emit changed();
        return;
    }

    TaxonomyNodeData node;
    node.kind = currentKind();
    node.name = normalizedName;
    node.description = description.trimmed();
    if (parentId > 0)
        node.parentId = parentId;
    m_busy = true;
    m_errorMessage.clear();
    m_statusMessage = tr("Creating %1...").arg(normalizedName);
    emit changed();
    emit createRequested(node);
}

void TaxonomyController::renameNode(qint64 id, const QString &name)
{
    const auto *existing = findNode(nodesFor(currentKind()), id);
    const QString normalizedName = name.trimmed();
    if (!existing || normalizedName.isEmpty() || normalizedName == existing->name)
        return;

    TaxonomyNodeData updated = *existing;
    updated.name = normalizedName;
    m_busy = true;
    m_errorMessage.clear();
    m_statusMessage = tr("Renaming %1...").arg(existing->name);
    emit changed();
    emit updateRequested(updated);
}

QVariantList TaxonomyController::moveParentOptions(qint64 id) const
{
    QVariantList rows;
    rows.append(QVariantMap{
        {QStringLiteral("id"), 0},
        {QStringLiteral("name"), tr("Top level")},
    });

    QSet<qint64> excluded;
    if (const auto *node = findNode(nodesFor(currentKind()), id))
        collectIds(*node, excluded);
    appendParentOptions(nodesFor(currentKind()), 0, excluded, rows);
    return rows;
}

void TaxonomyController::moveNode(qint64 id, qint64 parentId)
{
    const auto *existing = findNode(nodesFor(currentKind()), id);
    if (!existing)
        return;
    const std::optional<qint64> newParent = parentId > 0
        ? std::optional<qint64>(parentId) : std::nullopt;
    if (existing->parentId == newParent)
        return;

    m_busy = true;
    m_errorMessage.clear();
    m_statusMessage = tr("Moving %1...").arg(existing->name);
    emit changed();
    emit moveRequested(currentKind(), id, newParent);
}

void TaxonomyController::deleteNode(qint64 id)
{
    const auto *existing = findNode(nodesFor(currentKind()), id);
    if (!existing)
        return;
    m_busy = true;
    m_errorMessage.clear();
    m_statusMessage = tr("Deleting %1...").arg(existing->name);
    emit changed();
    emit deleteRequested(currentKind(), id);
}

void TaxonomyController::setNodes(TaxonomyKind kind,
                                  const QList<TaxonomyNodeData> &nodes)
{
    nodesFor(kind) = nodes;
    loadedFor(kind) = true;
    if (kind == currentKind()) {
        m_loading = false;
        m_busy = false;
        m_errorMessage.clear();
        emit changed();
    }
}

void TaxonomyController::setLoadError(TaxonomyKind kind,
                                      const QString &message)
{
    loadedFor(kind) = false;
    if (kind != currentKind())
        return;
    m_loading = false;
    m_busy = false;
    m_errorMessage = message;
    emit changed();
}

void TaxonomyController::completeMutation(TaxonomyKind kind,
                                          const QString &action)
{
    loadedFor(kind) = false;
    if (kind != currentKind())
        return;
    m_busy = false;
    m_statusMessage = action;
    requestCurrentType();
}

void TaxonomyController::setMutationError(TaxonomyKind kind,
                                          const QString &message)
{
    if (kind != currentKind())
        return;
    m_busy = false;
    m_loading = false;
    m_errorMessage = message;
    m_statusMessage.clear();
    emit changed();
}

void TaxonomyController::invalidate()
{
    m_categories.clear();
    m_ingredients.clear();
    m_tags.clear();
    m_categoriesLoaded = false;
    m_ingredientsLoaded = false;
    m_tagsLoaded = false;
    m_loading = false;
    m_busy = false;
    m_errorMessage.clear();
    m_statusMessage.clear();
    emit changed();
}

QString TaxonomyController::normalizedType(const QString &type)
{
    if (type == QStringLiteral("categories")
        || type == QStringLiteral("ingredient-taxonomies")
        || type == QStringLiteral("tags")) {
        return type;
    }
    return {};
}

TaxonomyKind TaxonomyController::kindForType(const QString &type)
{
    if (type == QStringLiteral("ingredient-taxonomies"))
        return TaxonomyKind::Ingredient;
    if (type == QStringLiteral("tags"))
        return TaxonomyKind::Tag;
    return TaxonomyKind::Category;
}

int TaxonomyController::recursiveCount(const QList<TaxonomyNodeData> &nodes)
{
    int count = nodes.size();
    for (const auto &node : nodes)
        count += recursiveCount(node.children);
    return count;
}

const TaxonomyNodeData *TaxonomyController::findNode(
    const QList<TaxonomyNodeData> &nodes, qint64 id)
{
    for (const auto &node : nodes) {
        if (node.id == id)
            return &node;
        if (const auto *found = findNode(node.children, id))
            return found;
    }
    return nullptr;
}

void TaxonomyController::collectIds(const TaxonomyNodeData &node,
                                    QSet<qint64> &ids)
{
    ids.insert(node.id);
    for (const auto &child : node.children)
        collectIds(child, ids);
}

void TaxonomyController::appendRows(const QList<TaxonomyNodeData> &nodes,
                                    int depth, QVariantList &rows) const
{
    for (const auto &node : nodes) {
        const bool hasChildren = !node.children.isEmpty();
        const bool expanded = !m_collapsedIds.contains(node.id);
        rows.append(QVariantMap{
            {QStringLiteral("id"), node.id},
            {QStringLiteral("parentId"), node.parentId.value_or(0)},
            {QStringLiteral("name"), node.name},
            {QStringLiteral("description"), node.description},
            {QStringLiteral("fullPath"), node.fullPath},
            {QStringLiteral("depth"), depth},
            {QStringLiteral("hasChildren"), hasChildren},
            {QStringLiteral("expanded"), expanded},
            {QStringLiteral("directCount"), node.directRecipeCount},
            {QStringLiteral("totalCount"), node.totalRecipeCount},
        });
        if (hasChildren && expanded)
            appendRows(node.children, depth + 1, rows);
    }
}

void TaxonomyController::appendParentOptions(
    const QList<TaxonomyNodeData> &nodes, int depth,
    const QSet<qint64> &excluded, QVariantList &rows) const
{
    for (const auto &node : nodes) {
        if (!excluded.contains(node.id)) {
            rows.append(QVariantMap{
                {QStringLiteral("id"), node.id},
                {QStringLiteral("name"),
                 QStringLiteral("-- ").repeated(depth) + node.name},
            });
        }
        appendParentOptions(node.children, depth + 1, excluded, rows);
    }
}

QList<TaxonomyNodeData> &TaxonomyController::nodesFor(TaxonomyKind kind)
{
    switch (kind) {
    case TaxonomyKind::Ingredient:
        return m_ingredients;
    case TaxonomyKind::Tag:
        return m_tags;
    case TaxonomyKind::Category:
    default:
        return m_categories;
    }
}

const QList<TaxonomyNodeData> &TaxonomyController::nodesFor(
    TaxonomyKind kind) const
{
    switch (kind) {
    case TaxonomyKind::Ingredient:
        return m_ingredients;
    case TaxonomyKind::Tag:
        return m_tags;
    case TaxonomyKind::Category:
    default:
        return m_categories;
    }
}

bool &TaxonomyController::loadedFor(TaxonomyKind kind)
{
    switch (kind) {
    case TaxonomyKind::Ingredient:
        return m_ingredientsLoaded;
    case TaxonomyKind::Tag:
        return m_tagsLoaded;
    case TaxonomyKind::Category:
    default:
        return m_categoriesLoaded;
    }
}

bool TaxonomyController::loadedFor(TaxonomyKind kind) const
{
    switch (kind) {
    case TaxonomyKind::Ingredient:
        return m_ingredientsLoaded;
    case TaxonomyKind::Tag:
        return m_tagsLoaded;
    case TaxonomyKind::Category:
    default:
        return m_categoriesLoaded;
    }
}

TaxonomyKind TaxonomyController::currentKind() const
{
    return kindForType(m_type);
}

void TaxonomyController::requestCurrentType()
{
    m_loading = true;
    m_errorMessage.clear();
    emit changed();
    emit loadRequested(currentKind());
}
