// SPDX-License-Identifier: GPL-3.0-only

#include "taxonomy_controller.h"

#include <QSignalSpy>
#include <QtTest>

class TaxonomyControllerTest : public QObject
{
    Q_OBJECT

private slots:
    void treeRowsAndCollapse();
    void mutationRequestsAndReload();
};

namespace {
QList<TaxonomyNodeData> categoryTree()
{
    TaxonomyNodeData leaf;
    leaf.id = 3;
    leaf.name = QStringLiteral("White Bread");
    leaf.parentId = 2;
    leaf.fullPath = QStringLiteral("Bread > Yeast > White Bread");

    TaxonomyNodeData child;
    child.id = 2;
    child.name = QStringLiteral("Yeast");
    child.parentId = 1;
    child.children = {leaf};

    TaxonomyNodeData root;
    root.id = 1;
    root.name = QStringLiteral("Bread");
    root.children = {child};
    return {root};
}
}

void TaxonomyControllerTest::treeRowsAndCollapse()
{
    TaxonomyController controller;
    controller.setNodes(TaxonomyKind::Category, categoryTree());
    QCOMPARE(controller.nodeCount(), 3);
    QCOMPARE(controller.items().size(), 3);
    QCOMPARE(controller.items().at(2).toMap().value(QStringLiteral("depth")).toInt(),
             2);

    controller.toggleExpanded(1);
    QCOMPARE(controller.items().size(), 1);
    controller.toggleExpanded(1);
    QCOMPARE(controller.items().size(), 3);

    const auto rootOptions = controller.moveParentOptions(1);
    QCOMPARE(rootOptions.size(), 1);
    QCOMPARE(rootOptions.first().toMap().value(QStringLiteral("id")).toInt(), 0);

    const auto leafOptions = controller.moveParentOptions(3);
    QCOMPARE(leafOptions.size(), 3);
    QCOMPARE(leafOptions.at(1).toMap().value(QStringLiteral("id")).toInt(), 1);
}

void TaxonomyControllerTest::mutationRequestsAndReload()
{
    qRegisterMetaType<TaxonomyNodeData>();
    qRegisterMetaType<TaxonomyKind>();
    qRegisterMetaType<std::optional<qint64>>();
    TaxonomyController controller;
    controller.setNodes(TaxonomyKind::Category, categoryTree());

    QSignalSpy updateSpy(&controller, &TaxonomyController::updateRequested);
    controller.renameNode(2, QStringLiteral("Wild Yeast"));
    QCOMPARE(updateSpy.count(), 1);
    QCOMPARE(qvariant_cast<TaxonomyNodeData>(updateSpy.first().at(0)).name,
             QStringLiteral("Wild Yeast"));
    QVERIFY(controller.busy());

    QSignalSpy loadSpy(&controller, &TaxonomyController::loadRequested);
    controller.completeMutation(TaxonomyKind::Category,
                                QStringLiteral("Taxonomy renamed"));
    QCOMPARE(loadSpy.count(), 1);
    QVERIFY(controller.loading());

    controller.setNodes(TaxonomyKind::Category, categoryTree());
    QSignalSpy moveSpy(&controller, &TaxonomyController::moveRequested);
    controller.moveNode(3, 0);
    QCOMPARE(moveSpy.count(), 1);
    const auto arguments = moveSpy.takeFirst();
    QCOMPARE(qvariant_cast<qint64>(arguments.at(1)), 3);
    const auto parent = qvariant_cast<std::optional<qint64>>(arguments.at(2));
    QVERIFY(!parent.has_value());

    QSignalSpy deleteSpy(&controller, &TaxonomyController::deleteRequested);
    controller.setMutationError(TaxonomyKind::Category,
                                QStringLiteral("move failed"));
    controller.deleteNode(2);
    QCOMPARE(deleteSpy.count(), 1);
}

QTEST_APPLESS_MAIN(TaxonomyControllerTest)

#include "taxonomy_controller_test.moc"
