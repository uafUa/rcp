// This is a generated file - do not edit.
//
// Generated from recipe.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class TaxonomyType extends $pb.ProtobufEnum {
  static const TaxonomyType TAXONOMY_TYPE_UNSPECIFIED =
      TaxonomyType._(0, _omitEnumNames ? '' : 'TAXONOMY_TYPE_UNSPECIFIED');
  static const TaxonomyType TAXONOMY_TYPE_CATEGORY =
      TaxonomyType._(1, _omitEnumNames ? '' : 'TAXONOMY_TYPE_CATEGORY');
  static const TaxonomyType TAXONOMY_TYPE_TAG =
      TaxonomyType._(2, _omitEnumNames ? '' : 'TAXONOMY_TYPE_TAG');
  static const TaxonomyType TAXONOMY_TYPE_INGREDIENT =
      TaxonomyType._(3, _omitEnumNames ? '' : 'TAXONOMY_TYPE_INGREDIENT');

  static const $core.List<TaxonomyType> values = <TaxonomyType>[
    TAXONOMY_TYPE_UNSPECIFIED,
    TAXONOMY_TYPE_CATEGORY,
    TAXONOMY_TYPE_TAG,
    TAXONOMY_TYPE_INGREDIENT,
  ];

  static final $core.List<TaxonomyType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static TaxonomyType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const TaxonomyType._(super.value, super.name);
}

class DeleteTaxonomyStrategy extends $pb.ProtobufEnum {
  static const DeleteTaxonomyStrategy DELETE_TAXONOMY_STRATEGY_UNSPECIFIED =
      DeleteTaxonomyStrategy._(
          0, _omitEnumNames ? '' : 'DELETE_TAXONOMY_STRATEGY_UNSPECIFIED');
  static const DeleteTaxonomyStrategy DELETE_TAXONOMY_STRATEGY_REPARENT =
      DeleteTaxonomyStrategy._(
          1, _omitEnumNames ? '' : 'DELETE_TAXONOMY_STRATEGY_REPARENT');
  static const DeleteTaxonomyStrategy DELETE_TAXONOMY_STRATEGY_CASCADE =
      DeleteTaxonomyStrategy._(
          2, _omitEnumNames ? '' : 'DELETE_TAXONOMY_STRATEGY_CASCADE');

  static const $core.List<DeleteTaxonomyStrategy> values =
      <DeleteTaxonomyStrategy>[
    DELETE_TAXONOMY_STRATEGY_UNSPECIFIED,
    DELETE_TAXONOMY_STRATEGY_REPARENT,
    DELETE_TAXONOMY_STRATEGY_CASCADE,
  ];

  static final $core.List<DeleteTaxonomyStrategy?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static DeleteTaxonomyStrategy? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DeleteTaxonomyStrategy._(super.value, super.name);
}

class PhysicalEntity extends $pb.ProtobufEnum {
  static const PhysicalEntity PHYSICAL_ENTITY_UNSPECIFIED =
      PhysicalEntity._(0, _omitEnumNames ? '' : 'PHYSICAL_ENTITY_UNSPECIFIED');
  static const PhysicalEntity PHYSICAL_ENTITY_WEIGHT =
      PhysicalEntity._(1, _omitEnumNames ? '' : 'PHYSICAL_ENTITY_WEIGHT');
  static const PhysicalEntity PHYSICAL_ENTITY_VOLUME =
      PhysicalEntity._(2, _omitEnumNames ? '' : 'PHYSICAL_ENTITY_VOLUME');
  static const PhysicalEntity PHYSICAL_ENTITY_COUNT =
      PhysicalEntity._(3, _omitEnumNames ? '' : 'PHYSICAL_ENTITY_COUNT');
  static const PhysicalEntity PHYSICAL_ENTITY_LENGTH =
      PhysicalEntity._(4, _omitEnumNames ? '' : 'PHYSICAL_ENTITY_LENGTH');
  static const PhysicalEntity PHYSICAL_ENTITY_TEMPERATURE =
      PhysicalEntity._(5, _omitEnumNames ? '' : 'PHYSICAL_ENTITY_TEMPERATURE');

  static const $core.List<PhysicalEntity> values = <PhysicalEntity>[
    PHYSICAL_ENTITY_UNSPECIFIED,
    PHYSICAL_ENTITY_WEIGHT,
    PHYSICAL_ENTITY_VOLUME,
    PHYSICAL_ENTITY_COUNT,
    PHYSICAL_ENTITY_LENGTH,
    PHYSICAL_ENTITY_TEMPERATURE,
  ];

  static final $core.List<PhysicalEntity?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static PhysicalEntity? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const PhysicalEntity._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
