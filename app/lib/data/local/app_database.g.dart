// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HabitRowsTable extends HabitRows
    with TableInfo<$HabitRowsTable, HabitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMemberIdMeta = const VerificationMeta(
    'ownerMemberId',
  );
  @override
  late final GeneratedColumn<String> ownerMemberId = GeneratedColumn<String>(
    'owner_member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleEnMeta = const VerificationMeta(
    'titleEn',
  );
  @override
  late final GeneratedColumn<String> titleEn = GeneratedColumn<String>(
    'title_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _polarityMeta = const VerificationMeta(
    'polarity',
  );
  @override
  late final GeneratedColumn<String> polarity = GeneratedColumn<String>(
    'polarity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('positive'),
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _targetEnMeta = const VerificationMeta(
    'targetEn',
  );
  @override
  late final GeneratedColumn<String> targetEn = GeneratedColumn<String>(
    'target_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerMemberId,
    title,
    titleEn,
    category,
    polarity,
    target,
    targetEn,
    frequency,
    active,
    sortOrder,
    version,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_member_id')) {
      context.handle(
        _ownerMemberIdMeta,
        ownerMemberId.isAcceptableOrUnknown(
          data['owner_member_id']!,
          _ownerMemberIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerMemberIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('title_en')) {
      context.handle(
        _titleEnMeta,
        titleEn.isAcceptableOrUnknown(data['title_en']!, _titleEnMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('polarity')) {
      context.handle(
        _polarityMeta,
        polarity.isAcceptableOrUnknown(data['polarity']!, _polarityMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('target_en')) {
      context.handle(
        _targetEnMeta,
        targetEn.isAcceptableOrUnknown(data['target_en']!, _targetEnMeta),
      );
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HabitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerMemberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_member_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      titleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_en'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      polarity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}polarity'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      targetEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_en'],
      ),
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HabitRowsTable createAlias(String alias) {
    return $HabitRowsTable(attachedDatabase, alias);
  }
}

class HabitRow extends DataClass implements Insertable<HabitRow> {
  final String id;
  final String ownerMemberId;
  final String title;
  final String? titleEn;
  final String category;
  final String polarity;
  final String target;
  final String? targetEn;
  final String frequency;
  final bool active;
  final int sortOrder;
  final int version;
  final DateTime createdAt;
  const HabitRow({
    required this.id,
    required this.ownerMemberId,
    required this.title,
    this.titleEn,
    required this.category,
    required this.polarity,
    required this.target,
    this.targetEn,
    required this.frequency,
    required this.active,
    required this.sortOrder,
    required this.version,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_member_id'] = Variable<String>(ownerMemberId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || titleEn != null) {
      map['title_en'] = Variable<String>(titleEn);
    }
    map['category'] = Variable<String>(category);
    map['polarity'] = Variable<String>(polarity);
    map['target'] = Variable<String>(target);
    if (!nullToAbsent || targetEn != null) {
      map['target_en'] = Variable<String>(targetEn);
    }
    map['frequency'] = Variable<String>(frequency);
    map['active'] = Variable<bool>(active);
    map['sort_order'] = Variable<int>(sortOrder);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HabitRowsCompanion toCompanion(bool nullToAbsent) {
    return HabitRowsCompanion(
      id: Value(id),
      ownerMemberId: Value(ownerMemberId),
      title: Value(title),
      titleEn: titleEn == null && nullToAbsent
          ? const Value.absent()
          : Value(titleEn),
      category: Value(category),
      polarity: Value(polarity),
      target: Value(target),
      targetEn: targetEn == null && nullToAbsent
          ? const Value.absent()
          : Value(targetEn),
      frequency: Value(frequency),
      active: Value(active),
      sortOrder: Value(sortOrder),
      version: Value(version),
      createdAt: Value(createdAt),
    );
  }

  factory HabitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitRow(
      id: serializer.fromJson<String>(json['id']),
      ownerMemberId: serializer.fromJson<String>(json['ownerMemberId']),
      title: serializer.fromJson<String>(json['title']),
      titleEn: serializer.fromJson<String?>(json['titleEn']),
      category: serializer.fromJson<String>(json['category']),
      polarity: serializer.fromJson<String>(json['polarity']),
      target: serializer.fromJson<String>(json['target']),
      targetEn: serializer.fromJson<String?>(json['targetEn']),
      frequency: serializer.fromJson<String>(json['frequency']),
      active: serializer.fromJson<bool>(json['active']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerMemberId': serializer.toJson<String>(ownerMemberId),
      'title': serializer.toJson<String>(title),
      'titleEn': serializer.toJson<String?>(titleEn),
      'category': serializer.toJson<String>(category),
      'polarity': serializer.toJson<String>(polarity),
      'target': serializer.toJson<String>(target),
      'targetEn': serializer.toJson<String?>(targetEn),
      'frequency': serializer.toJson<String>(frequency),
      'active': serializer.toJson<bool>(active),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HabitRow copyWith({
    String? id,
    String? ownerMemberId,
    String? title,
    Value<String?> titleEn = const Value.absent(),
    String? category,
    String? polarity,
    String? target,
    Value<String?> targetEn = const Value.absent(),
    String? frequency,
    bool? active,
    int? sortOrder,
    int? version,
    DateTime? createdAt,
  }) => HabitRow(
    id: id ?? this.id,
    ownerMemberId: ownerMemberId ?? this.ownerMemberId,
    title: title ?? this.title,
    titleEn: titleEn.present ? titleEn.value : this.titleEn,
    category: category ?? this.category,
    polarity: polarity ?? this.polarity,
    target: target ?? this.target,
    targetEn: targetEn.present ? targetEn.value : this.targetEn,
    frequency: frequency ?? this.frequency,
    active: active ?? this.active,
    sortOrder: sortOrder ?? this.sortOrder,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
  );
  HabitRow copyWithCompanion(HabitRowsCompanion data) {
    return HabitRow(
      id: data.id.present ? data.id.value : this.id,
      ownerMemberId: data.ownerMemberId.present
          ? data.ownerMemberId.value
          : this.ownerMemberId,
      title: data.title.present ? data.title.value : this.title,
      titleEn: data.titleEn.present ? data.titleEn.value : this.titleEn,
      category: data.category.present ? data.category.value : this.category,
      polarity: data.polarity.present ? data.polarity.value : this.polarity,
      target: data.target.present ? data.target.value : this.target,
      targetEn: data.targetEn.present ? data.targetEn.value : this.targetEn,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      active: data.active.present ? data.active.value : this.active,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitRow(')
          ..write('id: $id, ')
          ..write('ownerMemberId: $ownerMemberId, ')
          ..write('title: $title, ')
          ..write('titleEn: $titleEn, ')
          ..write('category: $category, ')
          ..write('polarity: $polarity, ')
          ..write('target: $target, ')
          ..write('targetEn: $targetEn, ')
          ..write('frequency: $frequency, ')
          ..write('active: $active, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerMemberId,
    title,
    titleEn,
    category,
    polarity,
    target,
    targetEn,
    frequency,
    active,
    sortOrder,
    version,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitRow &&
          other.id == this.id &&
          other.ownerMemberId == this.ownerMemberId &&
          other.title == this.title &&
          other.titleEn == this.titleEn &&
          other.category == this.category &&
          other.polarity == this.polarity &&
          other.target == this.target &&
          other.targetEn == this.targetEn &&
          other.frequency == this.frequency &&
          other.active == this.active &&
          other.sortOrder == this.sortOrder &&
          other.version == this.version &&
          other.createdAt == this.createdAt);
}

class HabitRowsCompanion extends UpdateCompanion<HabitRow> {
  final Value<String> id;
  final Value<String> ownerMemberId;
  final Value<String> title;
  final Value<String?> titleEn;
  final Value<String> category;
  final Value<String> polarity;
  final Value<String> target;
  final Value<String?> targetEn;
  final Value<String> frequency;
  final Value<bool> active;
  final Value<int> sortOrder;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HabitRowsCompanion({
    this.id = const Value.absent(),
    this.ownerMemberId = const Value.absent(),
    this.title = const Value.absent(),
    this.titleEn = const Value.absent(),
    this.category = const Value.absent(),
    this.polarity = const Value.absent(),
    this.target = const Value.absent(),
    this.targetEn = const Value.absent(),
    this.frequency = const Value.absent(),
    this.active = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitRowsCompanion.insert({
    required String id,
    required String ownerMemberId,
    required String title,
    this.titleEn = const Value.absent(),
    required String category,
    this.polarity = const Value.absent(),
    this.target = const Value.absent(),
    this.targetEn = const Value.absent(),
    this.frequency = const Value.absent(),
    this.active = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.version = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerMemberId = Value(ownerMemberId),
       title = Value(title),
       category = Value(category),
       createdAt = Value(createdAt);
  static Insertable<HabitRow> custom({
    Expression<String>? id,
    Expression<String>? ownerMemberId,
    Expression<String>? title,
    Expression<String>? titleEn,
    Expression<String>? category,
    Expression<String>? polarity,
    Expression<String>? target,
    Expression<String>? targetEn,
    Expression<String>? frequency,
    Expression<bool>? active,
    Expression<int>? sortOrder,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerMemberId != null) 'owner_member_id': ownerMemberId,
      if (title != null) 'title': title,
      if (titleEn != null) 'title_en': titleEn,
      if (category != null) 'category': category,
      if (polarity != null) 'polarity': polarity,
      if (target != null) 'target': target,
      if (targetEn != null) 'target_en': targetEn,
      if (frequency != null) 'frequency': frequency,
      if (active != null) 'active': active,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerMemberId,
    Value<String>? title,
    Value<String?>? titleEn,
    Value<String>? category,
    Value<String>? polarity,
    Value<String>? target,
    Value<String?>? targetEn,
    Value<String>? frequency,
    Value<bool>? active,
    Value<int>? sortOrder,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return HabitRowsCompanion(
      id: id ?? this.id,
      ownerMemberId: ownerMemberId ?? this.ownerMemberId,
      title: title ?? this.title,
      titleEn: titleEn ?? this.titleEn,
      category: category ?? this.category,
      polarity: polarity ?? this.polarity,
      target: target ?? this.target,
      targetEn: targetEn ?? this.targetEn,
      frequency: frequency ?? this.frequency,
      active: active ?? this.active,
      sortOrder: sortOrder ?? this.sortOrder,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerMemberId.present) {
      map['owner_member_id'] = Variable<String>(ownerMemberId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (titleEn.present) {
      map['title_en'] = Variable<String>(titleEn.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (polarity.present) {
      map['polarity'] = Variable<String>(polarity.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (targetEn.present) {
      map['target_en'] = Variable<String>(targetEn.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitRowsCompanion(')
          ..write('id: $id, ')
          ..write('ownerMemberId: $ownerMemberId, ')
          ..write('title: $title, ')
          ..write('titleEn: $titleEn, ')
          ..write('category: $category, ')
          ..write('polarity: $polarity, ')
          ..write('target: $target, ')
          ..write('targetEn: $targetEn, ')
          ..write('frequency: $frequency, ')
          ..write('active: $active, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitLogRowsTable extends HabitLogRows
    with TableInfo<$HabitLogRowsTable, HabitLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitLogRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientTimeMeta = const VerificationMeta(
    'clientTime',
  );
  @override
  late final GeneratedColumn<DateTime> clientTime = GeneratedColumn<DateTime>(
    'client_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    habitId,
    memberId,
    date,
    status,
    value,
    note,
    clientTime,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_log_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('client_time')) {
      context.handle(
        _clientTimeMeta,
        clientTime.isAcceptableOrUnknown(data['client_time']!, _clientTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_clientTimeMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  HabitLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitLogRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      clientTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_time'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $HabitLogRowsTable createAlias(String alias) {
    return $HabitLogRowsTable(attachedDatabase, alias);
  }
}

class HabitLogRow extends DataClass implements Insertable<HabitLogRow> {
  final String eventId;
  final String habitId;
  final String memberId;
  final String date;
  final String status;
  final double? value;
  final String? note;
  final DateTime clientTime;
  final DateTime? syncedAt;
  const HabitLogRow({
    required this.eventId,
    required this.habitId,
    required this.memberId,
    required this.date,
    required this.status,
    this.value,
    this.note,
    required this.clientTime,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['habit_id'] = Variable<String>(habitId);
    map['member_id'] = Variable<String>(memberId);
    map['date'] = Variable<String>(date);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<double>(value);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['client_time'] = Variable<DateTime>(clientTime);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  HabitLogRowsCompanion toCompanion(bool nullToAbsent) {
    return HabitLogRowsCompanion(
      eventId: Value(eventId),
      habitId: Value(habitId),
      memberId: Value(memberId),
      date: Value(date),
      status: Value(status),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      clientTime: Value(clientTime),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory HabitLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitLogRow(
      eventId: serializer.fromJson<String>(json['eventId']),
      habitId: serializer.fromJson<String>(json['habitId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      date: serializer.fromJson<String>(json['date']),
      status: serializer.fromJson<String>(json['status']),
      value: serializer.fromJson<double?>(json['value']),
      note: serializer.fromJson<String?>(json['note']),
      clientTime: serializer.fromJson<DateTime>(json['clientTime']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'habitId': serializer.toJson<String>(habitId),
      'memberId': serializer.toJson<String>(memberId),
      'date': serializer.toJson<String>(date),
      'status': serializer.toJson<String>(status),
      'value': serializer.toJson<double?>(value),
      'note': serializer.toJson<String?>(note),
      'clientTime': serializer.toJson<DateTime>(clientTime),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  HabitLogRow copyWith({
    String? eventId,
    String? habitId,
    String? memberId,
    String? date,
    String? status,
    Value<double?> value = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? clientTime,
    Value<DateTime?> syncedAt = const Value.absent(),
  }) => HabitLogRow(
    eventId: eventId ?? this.eventId,
    habitId: habitId ?? this.habitId,
    memberId: memberId ?? this.memberId,
    date: date ?? this.date,
    status: status ?? this.status,
    value: value.present ? value.value : this.value,
    note: note.present ? note.value : this.note,
    clientTime: clientTime ?? this.clientTime,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  HabitLogRow copyWithCompanion(HabitLogRowsCompanion data) {
    return HabitLogRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      date: data.date.present ? data.date.value : this.date,
      status: data.status.present ? data.status.value : this.status,
      value: data.value.present ? data.value.value : this.value,
      note: data.note.present ? data.note.value : this.note,
      clientTime: data.clientTime.present
          ? data.clientTime.value
          : this.clientTime,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitLogRow(')
          ..write('eventId: $eventId, ')
          ..write('habitId: $habitId, ')
          ..write('memberId: $memberId, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('value: $value, ')
          ..write('note: $note, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    habitId,
    memberId,
    date,
    status,
    value,
    note,
    clientTime,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitLogRow &&
          other.eventId == this.eventId &&
          other.habitId == this.habitId &&
          other.memberId == this.memberId &&
          other.date == this.date &&
          other.status == this.status &&
          other.value == this.value &&
          other.note == this.note &&
          other.clientTime == this.clientTime &&
          other.syncedAt == this.syncedAt);
}

class HabitLogRowsCompanion extends UpdateCompanion<HabitLogRow> {
  final Value<String> eventId;
  final Value<String> habitId;
  final Value<String> memberId;
  final Value<String> date;
  final Value<String> status;
  final Value<double?> value;
  final Value<String?> note;
  final Value<DateTime> clientTime;
  final Value<DateTime?> syncedAt;
  final Value<int> rowid;
  const HabitLogRowsCompanion({
    this.eventId = const Value.absent(),
    this.habitId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.date = const Value.absent(),
    this.status = const Value.absent(),
    this.value = const Value.absent(),
    this.note = const Value.absent(),
    this.clientTime = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitLogRowsCompanion.insert({
    required String eventId,
    required String habitId,
    required String memberId,
    required String date,
    required String status,
    this.value = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime clientTime,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       habitId = Value(habitId),
       memberId = Value(memberId),
       date = Value(date),
       status = Value(status),
       clientTime = Value(clientTime);
  static Insertable<HabitLogRow> custom({
    Expression<String>? eventId,
    Expression<String>? habitId,
    Expression<String>? memberId,
    Expression<String>? date,
    Expression<String>? status,
    Expression<double>? value,
    Expression<String>? note,
    Expression<DateTime>? clientTime,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (habitId != null) 'habit_id': habitId,
      if (memberId != null) 'member_id': memberId,
      if (date != null) 'date': date,
      if (status != null) 'status': status,
      if (value != null) 'value': value,
      if (note != null) 'note': note,
      if (clientTime != null) 'client_time': clientTime,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitLogRowsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? habitId,
    Value<String>? memberId,
    Value<String>? date,
    Value<String>? status,
    Value<double?>? value,
    Value<String?>? note,
    Value<DateTime>? clientTime,
    Value<DateTime?>? syncedAt,
    Value<int>? rowid,
  }) {
    return HabitLogRowsCompanion(
      eventId: eventId ?? this.eventId,
      habitId: habitId ?? this.habitId,
      memberId: memberId ?? this.memberId,
      date: date ?? this.date,
      status: status ?? this.status,
      value: value ?? this.value,
      note: note ?? this.note,
      clientTime: clientTime ?? this.clientTime,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (clientTime.present) {
      map['client_time'] = Variable<DateTime>(clientTime.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitLogRowsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('habitId: $habitId, ')
          ..write('memberId: $memberId, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('value: $value, ')
          ..write('note: $note, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyNoteRowsTable extends DailyNoteRows
    with TableInfo<$DailyNoteRowsTable, DailyNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyNoteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _clientTimeMeta = const VerificationMeta(
    'clientTime',
  );
  @override
  late final GeneratedColumn<DateTime> clientTime = GeneratedColumn<DateTime>(
    'client_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    noteId,
    memberId,
    date,
    mood,
    note,
    version,
    clientTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_note_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('client_time')) {
      context.handle(
        _clientTimeMeta,
        clientTime.isAcceptableOrUnknown(data['client_time']!, _clientTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_clientTimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId};
  @override
  DailyNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyNoteRow(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      clientTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_time'],
      )!,
    );
  }

  @override
  $DailyNoteRowsTable createAlias(String alias) {
    return $DailyNoteRowsTable(attachedDatabase, alias);
  }
}

class DailyNoteRow extends DataClass implements Insertable<DailyNoteRow> {
  final String noteId;
  final String memberId;
  final String date;
  final String? mood;
  final String note;
  final int version;
  final DateTime clientTime;
  const DailyNoteRow({
    required this.noteId,
    required this.memberId,
    required this.date,
    this.mood,
    required this.note,
    required this.version,
    required this.clientTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['member_id'] = Variable<String>(memberId);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<String>(mood);
    }
    map['note'] = Variable<String>(note);
    map['version'] = Variable<int>(version);
    map['client_time'] = Variable<DateTime>(clientTime);
    return map;
  }

  DailyNoteRowsCompanion toCompanion(bool nullToAbsent) {
    return DailyNoteRowsCompanion(
      noteId: Value(noteId),
      memberId: Value(memberId),
      date: Value(date),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      note: Value(note),
      version: Value(version),
      clientTime: Value(clientTime),
    );
  }

  factory DailyNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyNoteRow(
      noteId: serializer.fromJson<String>(json['noteId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      date: serializer.fromJson<String>(json['date']),
      mood: serializer.fromJson<String?>(json['mood']),
      note: serializer.fromJson<String>(json['note']),
      version: serializer.fromJson<int>(json['version']),
      clientTime: serializer.fromJson<DateTime>(json['clientTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'memberId': serializer.toJson<String>(memberId),
      'date': serializer.toJson<String>(date),
      'mood': serializer.toJson<String?>(mood),
      'note': serializer.toJson<String>(note),
      'version': serializer.toJson<int>(version),
      'clientTime': serializer.toJson<DateTime>(clientTime),
    };
  }

  DailyNoteRow copyWith({
    String? noteId,
    String? memberId,
    String? date,
    Value<String?> mood = const Value.absent(),
    String? note,
    int? version,
    DateTime? clientTime,
  }) => DailyNoteRow(
    noteId: noteId ?? this.noteId,
    memberId: memberId ?? this.memberId,
    date: date ?? this.date,
    mood: mood.present ? mood.value : this.mood,
    note: note ?? this.note,
    version: version ?? this.version,
    clientTime: clientTime ?? this.clientTime,
  );
  DailyNoteRow copyWithCompanion(DailyNoteRowsCompanion data) {
    return DailyNoteRow(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      date: data.date.present ? data.date.value : this.date,
      mood: data.mood.present ? data.mood.value : this.mood,
      note: data.note.present ? data.note.value : this.note,
      version: data.version.present ? data.version.value : this.version,
      clientTime: data.clientTime.present
          ? data.clientTime.value
          : this.clientTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyNoteRow(')
          ..write('noteId: $noteId, ')
          ..write('memberId: $memberId, ')
          ..write('date: $date, ')
          ..write('mood: $mood, ')
          ..write('note: $note, ')
          ..write('version: $version, ')
          ..write('clientTime: $clientTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(noteId, memberId, date, mood, note, version, clientTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyNoteRow &&
          other.noteId == this.noteId &&
          other.memberId == this.memberId &&
          other.date == this.date &&
          other.mood == this.mood &&
          other.note == this.note &&
          other.version == this.version &&
          other.clientTime == this.clientTime);
}

class DailyNoteRowsCompanion extends UpdateCompanion<DailyNoteRow> {
  final Value<String> noteId;
  final Value<String> memberId;
  final Value<String> date;
  final Value<String?> mood;
  final Value<String> note;
  final Value<int> version;
  final Value<DateTime> clientTime;
  final Value<int> rowid;
  const DailyNoteRowsCompanion({
    this.noteId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.date = const Value.absent(),
    this.mood = const Value.absent(),
    this.note = const Value.absent(),
    this.version = const Value.absent(),
    this.clientTime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyNoteRowsCompanion.insert({
    required String noteId,
    required String memberId,
    required String date,
    this.mood = const Value.absent(),
    required String note,
    this.version = const Value.absent(),
    required DateTime clientTime,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       memberId = Value(memberId),
       date = Value(date),
       note = Value(note),
       clientTime = Value(clientTime);
  static Insertable<DailyNoteRow> custom({
    Expression<String>? noteId,
    Expression<String>? memberId,
    Expression<String>? date,
    Expression<String>? mood,
    Expression<String>? note,
    Expression<int>? version,
    Expression<DateTime>? clientTime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (memberId != null) 'member_id': memberId,
      if (date != null) 'date': date,
      if (mood != null) 'mood': mood,
      if (note != null) 'note': note,
      if (version != null) 'version': version,
      if (clientTime != null) 'client_time': clientTime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyNoteRowsCompanion copyWith({
    Value<String>? noteId,
    Value<String>? memberId,
    Value<String>? date,
    Value<String?>? mood,
    Value<String>? note,
    Value<int>? version,
    Value<DateTime>? clientTime,
    Value<int>? rowid,
  }) {
    return DailyNoteRowsCompanion(
      noteId: noteId ?? this.noteId,
      memberId: memberId ?? this.memberId,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      version: version ?? this.version,
      clientTime: clientTime ?? this.clientTime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (clientTime.present) {
      map['client_time'] = Variable<DateTime>(clientTime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyNoteRowsCompanion(')
          ..write('noteId: $noteId, ')
          ..write('memberId: $memberId, ')
          ..write('date: $date, ')
          ..write('mood: $mood, ')
          ..write('note: $note, ')
          ..write('version: $version, ')
          ..write('clientTime: $clientTime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemberRowsTable extends MemberRows
    with TableInfo<$MemberRowsTable, MemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemberRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('member'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _removedAtMeta = const VerificationMeta(
    'removedAt',
  );
  @override
  late final GeneratedColumn<DateTime> removedAt = GeneratedColumn<DateTime>(
    'removed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    memberId,
    email,
    displayName,
    role,
    status,
    joinedAt,
    removedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'member_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    if (data.containsKey('removed_at')) {
      context.handle(
        _removedAtMeta,
        removedAt.isAcceptableOrUnknown(data['removed_at']!, _removedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {memberId};
  @override
  MemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberRow(
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}joined_at'],
      )!,
      removedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}removed_at'],
      ),
    );
  }

  @override
  $MemberRowsTable createAlias(String alias) {
    return $MemberRowsTable(attachedDatabase, alias);
  }
}

class MemberRow extends DataClass implements Insertable<MemberRow> {
  final String memberId;
  final String email;
  final String displayName;
  final String role;
  final String status;
  final DateTime joinedAt;
  final DateTime? removedAt;
  const MemberRow({
    required this.memberId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.status,
    required this.joinedAt,
    this.removedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['member_id'] = Variable<String>(memberId);
    map['email'] = Variable<String>(email);
    map['display_name'] = Variable<String>(displayName);
    map['role'] = Variable<String>(role);
    map['status'] = Variable<String>(status);
    map['joined_at'] = Variable<DateTime>(joinedAt);
    if (!nullToAbsent || removedAt != null) {
      map['removed_at'] = Variable<DateTime>(removedAt);
    }
    return map;
  }

  MemberRowsCompanion toCompanion(bool nullToAbsent) {
    return MemberRowsCompanion(
      memberId: Value(memberId),
      email: Value(email),
      displayName: Value(displayName),
      role: Value(role),
      status: Value(status),
      joinedAt: Value(joinedAt),
      removedAt: removedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(removedAt),
    );
  }

  factory MemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberRow(
      memberId: serializer.fromJson<String>(json['memberId']),
      email: serializer.fromJson<String>(json['email']),
      displayName: serializer.fromJson<String>(json['displayName']),
      role: serializer.fromJson<String>(json['role']),
      status: serializer.fromJson<String>(json['status']),
      joinedAt: serializer.fromJson<DateTime>(json['joinedAt']),
      removedAt: serializer.fromJson<DateTime?>(json['removedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'memberId': serializer.toJson<String>(memberId),
      'email': serializer.toJson<String>(email),
      'displayName': serializer.toJson<String>(displayName),
      'role': serializer.toJson<String>(role),
      'status': serializer.toJson<String>(status),
      'joinedAt': serializer.toJson<DateTime>(joinedAt),
      'removedAt': serializer.toJson<DateTime?>(removedAt),
    };
  }

  MemberRow copyWith({
    String? memberId,
    String? email,
    String? displayName,
    String? role,
    String? status,
    DateTime? joinedAt,
    Value<DateTime?> removedAt = const Value.absent(),
  }) => MemberRow(
    memberId: memberId ?? this.memberId,
    email: email ?? this.email,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    status: status ?? this.status,
    joinedAt: joinedAt ?? this.joinedAt,
    removedAt: removedAt.present ? removedAt.value : this.removedAt,
  );
  MemberRow copyWithCompanion(MemberRowsCompanion data) {
    return MemberRow(
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      email: data.email.present ? data.email.value : this.email,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      role: data.role.present ? data.role.value : this.role,
      status: data.status.present ? data.status.value : this.status,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      removedAt: data.removedAt.present ? data.removedAt.value : this.removedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberRow(')
          ..write('memberId: $memberId, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('removedAt: $removedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    memberId,
    email,
    displayName,
    role,
    status,
    joinedAt,
    removedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberRow &&
          other.memberId == this.memberId &&
          other.email == this.email &&
          other.displayName == this.displayName &&
          other.role == this.role &&
          other.status == this.status &&
          other.joinedAt == this.joinedAt &&
          other.removedAt == this.removedAt);
}

class MemberRowsCompanion extends UpdateCompanion<MemberRow> {
  final Value<String> memberId;
  final Value<String> email;
  final Value<String> displayName;
  final Value<String> role;
  final Value<String> status;
  final Value<DateTime> joinedAt;
  final Value<DateTime?> removedAt;
  final Value<int> rowid;
  const MemberRowsCompanion({
    this.memberId = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.role = const Value.absent(),
    this.status = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.removedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemberRowsCompanion.insert({
    required String memberId,
    required String email,
    required String displayName,
    this.role = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime joinedAt,
    this.removedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : memberId = Value(memberId),
       email = Value(email),
       displayName = Value(displayName),
       joinedAt = Value(joinedAt);
  static Insertable<MemberRow> custom({
    Expression<String>? memberId,
    Expression<String>? email,
    Expression<String>? displayName,
    Expression<String>? role,
    Expression<String>? status,
    Expression<DateTime>? joinedAt,
    Expression<DateTime>? removedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (memberId != null) 'member_id': memberId,
      if (email != null) 'email': email,
      if (displayName != null) 'display_name': displayName,
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (removedAt != null) 'removed_at': removedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemberRowsCompanion copyWith({
    Value<String>? memberId,
    Value<String>? email,
    Value<String>? displayName,
    Value<String>? role,
    Value<String>? status,
    Value<DateTime>? joinedAt,
    Value<DateTime?>? removedAt,
    Value<int>? rowid,
  }) {
    return MemberRowsCompanion(
      memberId: memberId ?? this.memberId,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      status: status ?? this.status,
      joinedAt: joinedAt ?? this.joinedAt,
      removedAt: removedAt ?? this.removedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (removedAt.present) {
      map['removed_at'] = Variable<DateTime>(removedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemberRowsCompanion(')
          ..write('memberId: $memberId, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('removedAt: $removedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InviteRowsTable extends InviteRows
    with TableInfo<$InviteRowsTable, InviteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InviteRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _inviteIdMeta = const VerificationMeta(
    'inviteId',
  );
  @override
  late final GeneratedColumn<String> inviteId = GeneratedColumn<String>(
    'invite_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenHashMeta = const VerificationMeta(
    'tokenHash',
  );
  @override
  late final GeneratedColumn<String> tokenHash = GeneratedColumn<String>(
    'token_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxUsesMeta = const VerificationMeta(
    'maxUses',
  );
  @override
  late final GeneratedColumn<int> maxUses = GeneratedColumn<int>(
    'max_uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(25),
  );
  static const VerificationMeta _usesMeta = const VerificationMeta('uses');
  @override
  late final GeneratedColumn<int> uses = GeneratedColumn<int>(
    'uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    inviteId,
    tokenHash,
    createdBy,
    expiresAt,
    maxUses,
    uses,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invite_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<InviteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('invite_id')) {
      context.handle(
        _inviteIdMeta,
        inviteId.isAcceptableOrUnknown(data['invite_id']!, _inviteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_inviteIdMeta);
    }
    if (data.containsKey('token_hash')) {
      context.handle(
        _tokenHashMeta,
        tokenHash.isAcceptableOrUnknown(data['token_hash']!, _tokenHashMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenHashMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('max_uses')) {
      context.handle(
        _maxUsesMeta,
        maxUses.isAcceptableOrUnknown(data['max_uses']!, _maxUsesMeta),
      );
    }
    if (data.containsKey('uses')) {
      context.handle(
        _usesMeta,
        uses.isAcceptableOrUnknown(data['uses']!, _usesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {inviteId};
  @override
  InviteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InviteRow(
      inviteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invite_id'],
      )!,
      tokenHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_hash'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
      maxUses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_uses'],
      )!,
      uses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uses'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $InviteRowsTable createAlias(String alias) {
    return $InviteRowsTable(attachedDatabase, alias);
  }
}

class InviteRow extends DataClass implements Insertable<InviteRow> {
  final String inviteId;
  final String tokenHash;
  final String createdBy;
  final DateTime expiresAt;
  final int maxUses;
  final int uses;
  final String status;
  const InviteRow({
    required this.inviteId,
    required this.tokenHash,
    required this.createdBy,
    required this.expiresAt,
    required this.maxUses,
    required this.uses,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['invite_id'] = Variable<String>(inviteId);
    map['token_hash'] = Variable<String>(tokenHash);
    map['created_by'] = Variable<String>(createdBy);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    map['max_uses'] = Variable<int>(maxUses);
    map['uses'] = Variable<int>(uses);
    map['status'] = Variable<String>(status);
    return map;
  }

  InviteRowsCompanion toCompanion(bool nullToAbsent) {
    return InviteRowsCompanion(
      inviteId: Value(inviteId),
      tokenHash: Value(tokenHash),
      createdBy: Value(createdBy),
      expiresAt: Value(expiresAt),
      maxUses: Value(maxUses),
      uses: Value(uses),
      status: Value(status),
    );
  }

  factory InviteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InviteRow(
      inviteId: serializer.fromJson<String>(json['inviteId']),
      tokenHash: serializer.fromJson<String>(json['tokenHash']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      maxUses: serializer.fromJson<int>(json['maxUses']),
      uses: serializer.fromJson<int>(json['uses']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'inviteId': serializer.toJson<String>(inviteId),
      'tokenHash': serializer.toJson<String>(tokenHash),
      'createdBy': serializer.toJson<String>(createdBy),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'maxUses': serializer.toJson<int>(maxUses),
      'uses': serializer.toJson<int>(uses),
      'status': serializer.toJson<String>(status),
    };
  }

  InviteRow copyWith({
    String? inviteId,
    String? tokenHash,
    String? createdBy,
    DateTime? expiresAt,
    int? maxUses,
    int? uses,
    String? status,
  }) => InviteRow(
    inviteId: inviteId ?? this.inviteId,
    tokenHash: tokenHash ?? this.tokenHash,
    createdBy: createdBy ?? this.createdBy,
    expiresAt: expiresAt ?? this.expiresAt,
    maxUses: maxUses ?? this.maxUses,
    uses: uses ?? this.uses,
    status: status ?? this.status,
  );
  InviteRow copyWithCompanion(InviteRowsCompanion data) {
    return InviteRow(
      inviteId: data.inviteId.present ? data.inviteId.value : this.inviteId,
      tokenHash: data.tokenHash.present ? data.tokenHash.value : this.tokenHash,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      maxUses: data.maxUses.present ? data.maxUses.value : this.maxUses,
      uses: data.uses.present ? data.uses.value : this.uses,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InviteRow(')
          ..write('inviteId: $inviteId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('createdBy: $createdBy, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('maxUses: $maxUses, ')
          ..write('uses: $uses, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    inviteId,
    tokenHash,
    createdBy,
    expiresAt,
    maxUses,
    uses,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InviteRow &&
          other.inviteId == this.inviteId &&
          other.tokenHash == this.tokenHash &&
          other.createdBy == this.createdBy &&
          other.expiresAt == this.expiresAt &&
          other.maxUses == this.maxUses &&
          other.uses == this.uses &&
          other.status == this.status);
}

class InviteRowsCompanion extends UpdateCompanion<InviteRow> {
  final Value<String> inviteId;
  final Value<String> tokenHash;
  final Value<String> createdBy;
  final Value<DateTime> expiresAt;
  final Value<int> maxUses;
  final Value<int> uses;
  final Value<String> status;
  final Value<int> rowid;
  const InviteRowsCompanion({
    this.inviteId = const Value.absent(),
    this.tokenHash = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.maxUses = const Value.absent(),
    this.uses = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InviteRowsCompanion.insert({
    required String inviteId,
    required String tokenHash,
    required String createdBy,
    required DateTime expiresAt,
    this.maxUses = const Value.absent(),
    this.uses = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : inviteId = Value(inviteId),
       tokenHash = Value(tokenHash),
       createdBy = Value(createdBy),
       expiresAt = Value(expiresAt);
  static Insertable<InviteRow> custom({
    Expression<String>? inviteId,
    Expression<String>? tokenHash,
    Expression<String>? createdBy,
    Expression<DateTime>? expiresAt,
    Expression<int>? maxUses,
    Expression<int>? uses,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (inviteId != null) 'invite_id': inviteId,
      if (tokenHash != null) 'token_hash': tokenHash,
      if (createdBy != null) 'created_by': createdBy,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (maxUses != null) 'max_uses': maxUses,
      if (uses != null) 'uses': uses,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InviteRowsCompanion copyWith({
    Value<String>? inviteId,
    Value<String>? tokenHash,
    Value<String>? createdBy,
    Value<DateTime>? expiresAt,
    Value<int>? maxUses,
    Value<int>? uses,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return InviteRowsCompanion(
      inviteId: inviteId ?? this.inviteId,
      tokenHash: tokenHash ?? this.tokenHash,
      createdBy: createdBy ?? this.createdBy,
      expiresAt: expiresAt ?? this.expiresAt,
      maxUses: maxUses ?? this.maxUses,
      uses: uses ?? this.uses,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (inviteId.present) {
      map['invite_id'] = Variable<String>(inviteId.value);
    }
    if (tokenHash.present) {
      map['token_hash'] = Variable<String>(tokenHash.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (maxUses.present) {
      map['max_uses'] = Variable<int>(maxUses.value);
    }
    if (uses.present) {
      map['uses'] = Variable<int>(uses.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InviteRowsCompanion(')
          ..write('inviteId: $inviteId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('createdBy: $createdBy, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('maxUses: $maxUses, ')
          ..write('uses: $uses, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalRowsTable extends GoalRows with TableInfo<$GoalRowsTable, GoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetRateMeta = const VerificationMeta(
    'targetRate',
  );
  @override
  late final GeneratedColumn<double> targetRate = GeneratedColumn<double>(
    'target_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    goalId,
    memberId,
    habitId,
    startDate,
    endDate,
    targetRate,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('target_rate')) {
      context.handle(
        _targetRateMeta,
        targetRate.isAcceptableOrUnknown(data['target_rate']!, _targetRateMeta),
      );
    } else if (isInserting) {
      context.missing(_targetRateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {goalId};
  @override
  GoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalRow(
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
      targetRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_rate'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $GoalRowsTable createAlias(String alias) {
    return $GoalRowsTable(attachedDatabase, alias);
  }
}

class GoalRow extends DataClass implements Insertable<GoalRow> {
  final String goalId;
  final String memberId;
  final String? habitId;
  final String startDate;
  final String endDate;
  final double targetRate;
  final String status;
  const GoalRow({
    required this.goalId,
    required this.memberId,
    this.habitId,
    required this.startDate,
    required this.endDate,
    required this.targetRate,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['goal_id'] = Variable<String>(goalId);
    map['member_id'] = Variable<String>(memberId);
    if (!nullToAbsent || habitId != null) {
      map['habit_id'] = Variable<String>(habitId);
    }
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['target_rate'] = Variable<double>(targetRate);
    map['status'] = Variable<String>(status);
    return map;
  }

  GoalRowsCompanion toCompanion(bool nullToAbsent) {
    return GoalRowsCompanion(
      goalId: Value(goalId),
      memberId: Value(memberId),
      habitId: habitId == null && nullToAbsent
          ? const Value.absent()
          : Value(habitId),
      startDate: Value(startDate),
      endDate: Value(endDate),
      targetRate: Value(targetRate),
      status: Value(status),
    );
  }

  factory GoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalRow(
      goalId: serializer.fromJson<String>(json['goalId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      habitId: serializer.fromJson<String?>(json['habitId']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      targetRate: serializer.fromJson<double>(json['targetRate']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'goalId': serializer.toJson<String>(goalId),
      'memberId': serializer.toJson<String>(memberId),
      'habitId': serializer.toJson<String?>(habitId),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'targetRate': serializer.toJson<double>(targetRate),
      'status': serializer.toJson<String>(status),
    };
  }

  GoalRow copyWith({
    String? goalId,
    String? memberId,
    Value<String?> habitId = const Value.absent(),
    String? startDate,
    String? endDate,
    double? targetRate,
    String? status,
  }) => GoalRow(
    goalId: goalId ?? this.goalId,
    memberId: memberId ?? this.memberId,
    habitId: habitId.present ? habitId.value : this.habitId,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    targetRate: targetRate ?? this.targetRate,
    status: status ?? this.status,
  );
  GoalRow copyWithCompanion(GoalRowsCompanion data) {
    return GoalRow(
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      targetRate: data.targetRate.present
          ? data.targetRate.value
          : this.targetRate,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalRow(')
          ..write('goalId: $goalId, ')
          ..write('memberId: $memberId, ')
          ..write('habitId: $habitId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('targetRate: $targetRate, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    goalId,
    memberId,
    habitId,
    startDate,
    endDate,
    targetRate,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalRow &&
          other.goalId == this.goalId &&
          other.memberId == this.memberId &&
          other.habitId == this.habitId &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.targetRate == this.targetRate &&
          other.status == this.status);
}

class GoalRowsCompanion extends UpdateCompanion<GoalRow> {
  final Value<String> goalId;
  final Value<String> memberId;
  final Value<String?> habitId;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<double> targetRate;
  final Value<String> status;
  final Value<int> rowid;
  const GoalRowsCompanion({
    this.goalId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.habitId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.targetRate = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalRowsCompanion.insert({
    required String goalId,
    required String memberId,
    this.habitId = const Value.absent(),
    required String startDate,
    required String endDate,
    required double targetRate,
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : goalId = Value(goalId),
       memberId = Value(memberId),
       startDate = Value(startDate),
       endDate = Value(endDate),
       targetRate = Value(targetRate);
  static Insertable<GoalRow> custom({
    Expression<String>? goalId,
    Expression<String>? memberId,
    Expression<String>? habitId,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<double>? targetRate,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (goalId != null) 'goal_id': goalId,
      if (memberId != null) 'member_id': memberId,
      if (habitId != null) 'habit_id': habitId,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (targetRate != null) 'target_rate': targetRate,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalRowsCompanion copyWith({
    Value<String>? goalId,
    Value<String>? memberId,
    Value<String?>? habitId,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<double>? targetRate,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return GoalRowsCompanion(
      goalId: goalId ?? this.goalId,
      memberId: memberId ?? this.memberId,
      habitId: habitId ?? this.habitId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      targetRate: targetRate ?? this.targetRate,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (targetRate.present) {
      map['target_rate'] = Variable<double>(targetRate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalRowsCompanion(')
          ..write('goalId: $goalId, ')
          ..write('memberId: $memberId, ')
          ..write('habitId: $habitId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('targetRate: $targetRate, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingRowsTable extends SettingRows
    with TableInfo<$SettingRowsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'setting_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingRowsTable createAlias(String alias) {
    return $SettingRowsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingRowsCompanion toCompanion(bool nullToAbsent) {
    return SettingRowsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingRowsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingRowsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingRowsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingRowsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingRowsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingRowsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingRowsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueRowsTable extends SyncQueueRows
    with TableInfo<$SyncQueueRowsTable, SyncQueueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    operation,
    payload,
    attempts,
    lastError,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncQueueRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncQueueRowsTable createAlias(String alias) {
    return $SyncQueueRowsTable(attachedDatabase, alias);
  }
}

class SyncQueueRow extends DataClass implements Insertable<SyncQueueRow> {
  final int id;
  final String entityType;
  final String entityId;
  final String operation;
  final String payload;
  final int attempts;
  final String? lastError;
  final DateTime createdAt;
  const SyncQueueRow({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.attempts,
    this.lastError,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload'] = Variable<String>(payload);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncQueueRowsCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueRowsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payload: Value(payload),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory SyncQueueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueRow(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String>(json['payload']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String>(payload),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncQueueRow copyWith({
    int? id,
    String? entityType,
    String? entityId,
    String? operation,
    String? payload,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
  }) => SyncQueueRow(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operation: operation ?? this.operation,
    payload: payload ?? this.payload,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncQueueRow copyWithCompanion(SyncQueueRowsCompanion data) {
    return SyncQueueRow(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueRow(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    operation,
    payload,
    attempts,
    lastError,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueRow &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class SyncQueueRowsCompanion extends UpdateCompanion<SyncQueueRow> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payload;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  const SyncQueueRowsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncQueueRowsCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required String entityId,
    required String operation,
    required String payload,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
  }) : entityType = Value(entityType),
       entityId = Value(entityId),
       operation = Value(operation),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<SyncQueueRow> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncQueueRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operation,
    Value<String>? payload,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
  }) {
    return SyncQueueRowsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueRowsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReportSnapshotRowsTable extends ReportSnapshotRows
    with TableInfo<$ReportSnapshotRowsTable, ReportSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReportSnapshotRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangeStartMeta = const VerificationMeta(
    'rangeStart',
  );
  @override
  late final GeneratedColumn<String> rangeStart = GeneratedColumn<String>(
    'range_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangeEndMeta = const VerificationMeta(
    'rangeEnd',
  );
  @override
  late final GeneratedColumn<String> rangeEnd = GeneratedColumn<String>(
    'range_end',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    rangeStart,
    rangeEnd,
    memberId,
    payload,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'report_snapshot_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReportSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('range_start')) {
      context.handle(
        _rangeStartMeta,
        rangeStart.isAcceptableOrUnknown(data['range_start']!, _rangeStartMeta),
      );
    } else if (isInserting) {
      context.missing(_rangeStartMeta);
    }
    if (data.containsKey('range_end')) {
      context.handle(
        _rangeEndMeta,
        rangeEnd.isAcceptableOrUnknown(data['range_end']!, _rangeEndMeta),
      );
    } else if (isInserting) {
      context.missing(_rangeEndMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReportSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReportSnapshotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      rangeStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}range_start'],
      )!,
      rangeEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}range_end'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ReportSnapshotRowsTable createAlias(String alias) {
    return $ReportSnapshotRowsTable(attachedDatabase, alias);
  }
}

class ReportSnapshotRow extends DataClass
    implements Insertable<ReportSnapshotRow> {
  final String id;
  final String kind;
  final String rangeStart;
  final String rangeEnd;
  final String memberId;
  final String payload;
  final DateTime createdAt;
  const ReportSnapshotRow({
    required this.id,
    required this.kind,
    required this.rangeStart,
    required this.rangeEnd,
    required this.memberId,
    required this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['range_start'] = Variable<String>(rangeStart);
    map['range_end'] = Variable<String>(rangeEnd);
    map['member_id'] = Variable<String>(memberId);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ReportSnapshotRowsCompanion toCompanion(bool nullToAbsent) {
    return ReportSnapshotRowsCompanion(
      id: Value(id),
      kind: Value(kind),
      rangeStart: Value(rangeStart),
      rangeEnd: Value(rangeEnd),
      memberId: Value(memberId),
      payload: Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory ReportSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReportSnapshotRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      rangeStart: serializer.fromJson<String>(json['rangeStart']),
      rangeEnd: serializer.fromJson<String>(json['rangeEnd']),
      memberId: serializer.fromJson<String>(json['memberId']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'rangeStart': serializer.toJson<String>(rangeStart),
      'rangeEnd': serializer.toJson<String>(rangeEnd),
      'memberId': serializer.toJson<String>(memberId),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ReportSnapshotRow copyWith({
    String? id,
    String? kind,
    String? rangeStart,
    String? rangeEnd,
    String? memberId,
    String? payload,
    DateTime? createdAt,
  }) => ReportSnapshotRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    rangeStart: rangeStart ?? this.rangeStart,
    rangeEnd: rangeEnd ?? this.rangeEnd,
    memberId: memberId ?? this.memberId,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  ReportSnapshotRow copyWithCompanion(ReportSnapshotRowsCompanion data) {
    return ReportSnapshotRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      rangeStart: data.rangeStart.present
          ? data.rangeStart.value
          : this.rangeStart,
      rangeEnd: data.rangeEnd.present ? data.rangeEnd.value : this.rangeEnd,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReportSnapshotRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('memberId: $memberId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, rangeStart, rangeEnd, memberId, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReportSnapshotRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.rangeStart == this.rangeStart &&
          other.rangeEnd == this.rangeEnd &&
          other.memberId == this.memberId &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class ReportSnapshotRowsCompanion extends UpdateCompanion<ReportSnapshotRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> rangeStart;
  final Value<String> rangeEnd;
  final Value<String> memberId;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ReportSnapshotRowsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.rangeStart = const Value.absent(),
    this.rangeEnd = const Value.absent(),
    this.memberId = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReportSnapshotRowsCompanion.insert({
    required String id,
    required String kind,
    required String rangeStart,
    required String rangeEnd,
    required String memberId,
    required String payload,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       rangeStart = Value(rangeStart),
       rangeEnd = Value(rangeEnd),
       memberId = Value(memberId),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<ReportSnapshotRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? rangeStart,
    Expression<String>? rangeEnd,
    Expression<String>? memberId,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (rangeStart != null) 'range_start': rangeStart,
      if (rangeEnd != null) 'range_end': rangeEnd,
      if (memberId != null) 'member_id': memberId,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReportSnapshotRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? rangeStart,
    Value<String>? rangeEnd,
    Value<String>? memberId,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ReportSnapshotRowsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      memberId: memberId ?? this.memberId,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rangeStart.present) {
      map['range_start'] = Variable<String>(rangeStart.value);
    }
    if (rangeEnd.present) {
      map['range_end'] = Variable<String>(rangeEnd.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReportSnapshotRowsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('memberId: $memberId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorRowsTable extends SyncCursorRows
    with TableInfo<$SyncCursorRowsTable, SyncCursorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursor_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCursorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncCursorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCursorRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SyncCursorRowsTable createAlias(String alias) {
    return $SyncCursorRowsTable(attachedDatabase, alias);
  }
}

class SyncCursorRow extends DataClass implements Insertable<SyncCursorRow> {
  final String key;
  final String value;
  const SyncCursorRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncCursorRowsCompanion toCompanion(bool nullToAbsent) {
    return SyncCursorRowsCompanion(key: Value(key), value: Value(value));
  }

  factory SyncCursorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCursorRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncCursorRow copyWith({String? key, String? value}) =>
      SyncCursorRow(key: key ?? this.key, value: value ?? this.value);
  SyncCursorRow copyWithCompanion(SyncCursorRowsCompanion data) {
    return SyncCursorRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCursorRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncCursorRowsCompanion extends UpdateCompanion<SyncCursorRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncCursorRowsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCursorRowsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SyncCursorRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCursorRowsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SyncCursorRowsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorRowsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditRowsTable extends AuditRows
    with TableInfo<$AuditRowsTable, AuditRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _auditIdMeta = const VerificationMeta(
    'auditId',
  );
  @override
  late final GeneratedColumn<String> auditId = GeneratedColumn<String>(
    'audit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorMemberIdMeta = const VerificationMeta(
    'actorMemberId',
  );
  @override
  late final GeneratedColumn<String> actorMemberId = GeneratedColumn<String>(
    'actor_member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    auditId,
    actorMemberId,
    action,
    entityId,
    timestamp,
    details,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('audit_id')) {
      context.handle(
        _auditIdMeta,
        auditId.isAcceptableOrUnknown(data['audit_id']!, _auditIdMeta),
      );
    } else if (isInserting) {
      context.missing(_auditIdMeta);
    }
    if (data.containsKey('actor_member_id')) {
      context.handle(
        _actorMemberIdMeta,
        actorMemberId.isAcceptableOrUnknown(
          data['actor_member_id']!,
          _actorMemberIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actorMemberIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {auditId};
  @override
  AuditRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditRow(
      auditId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audit_id'],
      )!,
      actorMemberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_member_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
    );
  }

  @override
  $AuditRowsTable createAlias(String alias) {
    return $AuditRowsTable(attachedDatabase, alias);
  }
}

class AuditRow extends DataClass implements Insertable<AuditRow> {
  final String auditId;
  final String actorMemberId;
  final String action;
  final String entityId;
  final DateTime timestamp;
  final String? details;
  const AuditRow({
    required this.auditId,
    required this.actorMemberId,
    required this.action,
    required this.entityId,
    required this.timestamp,
    this.details,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['audit_id'] = Variable<String>(auditId);
    map['actor_member_id'] = Variable<String>(actorMemberId);
    map['action'] = Variable<String>(action);
    map['entity_id'] = Variable<String>(entityId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    return map;
  }

  AuditRowsCompanion toCompanion(bool nullToAbsent) {
    return AuditRowsCompanion(
      auditId: Value(auditId),
      actorMemberId: Value(actorMemberId),
      action: Value(action),
      entityId: Value(entityId),
      timestamp: Value(timestamp),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
    );
  }

  factory AuditRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditRow(
      auditId: serializer.fromJson<String>(json['auditId']),
      actorMemberId: serializer.fromJson<String>(json['actorMemberId']),
      action: serializer.fromJson<String>(json['action']),
      entityId: serializer.fromJson<String>(json['entityId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      details: serializer.fromJson<String?>(json['details']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'auditId': serializer.toJson<String>(auditId),
      'actorMemberId': serializer.toJson<String>(actorMemberId),
      'action': serializer.toJson<String>(action),
      'entityId': serializer.toJson<String>(entityId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'details': serializer.toJson<String?>(details),
    };
  }

  AuditRow copyWith({
    String? auditId,
    String? actorMemberId,
    String? action,
    String? entityId,
    DateTime? timestamp,
    Value<String?> details = const Value.absent(),
  }) => AuditRow(
    auditId: auditId ?? this.auditId,
    actorMemberId: actorMemberId ?? this.actorMemberId,
    action: action ?? this.action,
    entityId: entityId ?? this.entityId,
    timestamp: timestamp ?? this.timestamp,
    details: details.present ? details.value : this.details,
  );
  AuditRow copyWithCompanion(AuditRowsCompanion data) {
    return AuditRow(
      auditId: data.auditId.present ? data.auditId.value : this.auditId,
      actorMemberId: data.actorMemberId.present
          ? data.actorMemberId.value
          : this.actorMemberId,
      action: data.action.present ? data.action.value : this.action,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      details: data.details.present ? data.details.value : this.details,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditRow(')
          ..write('auditId: $auditId, ')
          ..write('actorMemberId: $actorMemberId, ')
          ..write('action: $action, ')
          ..write('entityId: $entityId, ')
          ..write('timestamp: $timestamp, ')
          ..write('details: $details')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(auditId, actorMemberId, action, entityId, timestamp, details);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditRow &&
          other.auditId == this.auditId &&
          other.actorMemberId == this.actorMemberId &&
          other.action == this.action &&
          other.entityId == this.entityId &&
          other.timestamp == this.timestamp &&
          other.details == this.details);
}

class AuditRowsCompanion extends UpdateCompanion<AuditRow> {
  final Value<String> auditId;
  final Value<String> actorMemberId;
  final Value<String> action;
  final Value<String> entityId;
  final Value<DateTime> timestamp;
  final Value<String?> details;
  final Value<int> rowid;
  const AuditRowsCompanion({
    this.auditId = const Value.absent(),
    this.actorMemberId = const Value.absent(),
    this.action = const Value.absent(),
    this.entityId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.details = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditRowsCompanion.insert({
    required String auditId,
    required String actorMemberId,
    required String action,
    required String entityId,
    required DateTime timestamp,
    this.details = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : auditId = Value(auditId),
       actorMemberId = Value(actorMemberId),
       action = Value(action),
       entityId = Value(entityId),
       timestamp = Value(timestamp);
  static Insertable<AuditRow> custom({
    Expression<String>? auditId,
    Expression<String>? actorMemberId,
    Expression<String>? action,
    Expression<String>? entityId,
    Expression<DateTime>? timestamp,
    Expression<String>? details,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (auditId != null) 'audit_id': auditId,
      if (actorMemberId != null) 'actor_member_id': actorMemberId,
      if (action != null) 'action': action,
      if (entityId != null) 'entity_id': entityId,
      if (timestamp != null) 'timestamp': timestamp,
      if (details != null) 'details': details,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditRowsCompanion copyWith({
    Value<String>? auditId,
    Value<String>? actorMemberId,
    Value<String>? action,
    Value<String>? entityId,
    Value<DateTime>? timestamp,
    Value<String?>? details,
    Value<int>? rowid,
  }) {
    return AuditRowsCompanion(
      auditId: auditId ?? this.auditId,
      actorMemberId: actorMemberId ?? this.actorMemberId,
      action: action ?? this.action,
      entityId: entityId ?? this.entityId,
      timestamp: timestamp ?? this.timestamp,
      details: details ?? this.details,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (auditId.present) {
      map['audit_id'] = Variable<String>(auditId.value);
    }
    if (actorMemberId.present) {
      map['actor_member_id'] = Variable<String>(actorMemberId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditRowsCompanion(')
          ..write('auditId: $auditId, ')
          ..write('actorMemberId: $actorMemberId, ')
          ..write('action: $action, ')
          ..write('entityId: $entityId, ')
          ..write('timestamp: $timestamp, ')
          ..write('details: $details, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HabitRowsTable habitRows = $HabitRowsTable(this);
  late final $HabitLogRowsTable habitLogRows = $HabitLogRowsTable(this);
  late final $DailyNoteRowsTable dailyNoteRows = $DailyNoteRowsTable(this);
  late final $MemberRowsTable memberRows = $MemberRowsTable(this);
  late final $InviteRowsTable inviteRows = $InviteRowsTable(this);
  late final $GoalRowsTable goalRows = $GoalRowsTable(this);
  late final $SettingRowsTable settingRows = $SettingRowsTable(this);
  late final $SyncQueueRowsTable syncQueueRows = $SyncQueueRowsTable(this);
  late final $ReportSnapshotRowsTable reportSnapshotRows =
      $ReportSnapshotRowsTable(this);
  late final $SyncCursorRowsTable syncCursorRows = $SyncCursorRowsTable(this);
  late final $AuditRowsTable auditRows = $AuditRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    habitRows,
    habitLogRows,
    dailyNoteRows,
    memberRows,
    inviteRows,
    goalRows,
    settingRows,
    syncQueueRows,
    reportSnapshotRows,
    syncCursorRows,
    auditRows,
  ];
}

typedef $$HabitRowsTableCreateCompanionBuilder =
    HabitRowsCompanion Function({
      required String id,
      required String ownerMemberId,
      required String title,
      Value<String?> titleEn,
      required String category,
      Value<String> polarity,
      Value<String> target,
      Value<String?> targetEn,
      Value<String> frequency,
      Value<bool> active,
      Value<int> sortOrder,
      Value<int> version,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$HabitRowsTableUpdateCompanionBuilder =
    HabitRowsCompanion Function({
      Value<String> id,
      Value<String> ownerMemberId,
      Value<String> title,
      Value<String?> titleEn,
      Value<String> category,
      Value<String> polarity,
      Value<String> target,
      Value<String?> targetEn,
      Value<String> frequency,
      Value<bool> active,
      Value<int> sortOrder,
      Value<int> version,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$HabitRowsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerMemberId => $composableBuilder(
    column: $table.ownerMemberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get polarity => $composableBuilder(
    column: $table.polarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetEn => $composableBuilder(
    column: $table.targetEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HabitRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerMemberId => $composableBuilder(
    column: $table.ownerMemberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polarity => $composableBuilder(
    column: $table.polarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetEn => $composableBuilder(
    column: $table.targetEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerMemberId => $composableBuilder(
    column: $table.ownerMemberId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get titleEn =>
      $composableBuilder(column: $table.titleEn, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get polarity =>
      $composableBuilder(column: $table.polarity, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get targetEn =>
      $composableBuilder(column: $table.targetEn, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HabitRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitRowsTable,
          HabitRow,
          $$HabitRowsTableFilterComposer,
          $$HabitRowsTableOrderingComposer,
          $$HabitRowsTableAnnotationComposer,
          $$HabitRowsTableCreateCompanionBuilder,
          $$HabitRowsTableUpdateCompanionBuilder,
          (HabitRow, BaseReferences<_$AppDatabase, $HabitRowsTable, HabitRow>),
          HabitRow,
          PrefetchHooks Function()
        > {
  $$HabitRowsTableTableManager(_$AppDatabase db, $HabitRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerMemberId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> titleEn = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> polarity = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String?> targetEn = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitRowsCompanion(
                id: id,
                ownerMemberId: ownerMemberId,
                title: title,
                titleEn: titleEn,
                category: category,
                polarity: polarity,
                target: target,
                targetEn: targetEn,
                frequency: frequency,
                active: active,
                sortOrder: sortOrder,
                version: version,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerMemberId,
                required String title,
                Value<String?> titleEn = const Value.absent(),
                required String category,
                Value<String> polarity = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String?> targetEn = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => HabitRowsCompanion.insert(
                id: id,
                ownerMemberId: ownerMemberId,
                title: title,
                titleEn: titleEn,
                category: category,
                polarity: polarity,
                target: target,
                targetEn: targetEn,
                frequency: frequency,
                active: active,
                sortOrder: sortOrder,
                version: version,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitRowsTable, HabitRow>(table),
                  BaseReferences<_$AppDatabase, $HabitRowsTable, HabitRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitRowsTable,
      HabitRow,
      $$HabitRowsTableFilterComposer,
      $$HabitRowsTableOrderingComposer,
      $$HabitRowsTableAnnotationComposer,
      $$HabitRowsTableCreateCompanionBuilder,
      $$HabitRowsTableUpdateCompanionBuilder,
      (HabitRow, BaseReferences<_$AppDatabase, $HabitRowsTable, HabitRow>),
      HabitRow,
      PrefetchHooks Function()
    >;
typedef $$HabitLogRowsTableCreateCompanionBuilder =
    HabitLogRowsCompanion Function({
      required String eventId,
      required String habitId,
      required String memberId,
      required String date,
      required String status,
      Value<double?> value,
      Value<String?> note,
      required DateTime clientTime,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });
typedef $$HabitLogRowsTableUpdateCompanionBuilder =
    HabitLogRowsCompanion Function({
      Value<String> eventId,
      Value<String> habitId,
      Value<String> memberId,
      Value<String> date,
      Value<String> status,
      Value<double?> value,
      Value<String?> note,
      Value<DateTime> clientTime,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });

class $$HabitLogRowsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitLogRowsTable> {
  $$HabitLogRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientTime => $composableBuilder(
    column: $table.clientTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HabitLogRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitLogRowsTable> {
  $$HabitLogRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientTime => $composableBuilder(
    column: $table.clientTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitLogRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitLogRowsTable> {
  $$HabitLogRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get habitId =>
      $composableBuilder(column: $table.habitId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get clientTime => $composableBuilder(
    column: $table.clientTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$HabitLogRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitLogRowsTable,
          HabitLogRow,
          $$HabitLogRowsTableFilterComposer,
          $$HabitLogRowsTableOrderingComposer,
          $$HabitLogRowsTableAnnotationComposer,
          $$HabitLogRowsTableCreateCompanionBuilder,
          $$HabitLogRowsTableUpdateCompanionBuilder,
          (
            HabitLogRow,
            BaseReferences<_$AppDatabase, $HabitLogRowsTable, HabitLogRow>,
          ),
          HabitLogRow,
          PrefetchHooks Function()
        > {
  $$HabitLogRowsTableTableManager(_$AppDatabase db, $HabitLogRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitLogRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitLogRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitLogRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> habitId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double?> value = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> clientTime = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitLogRowsCompanion(
                eventId: eventId,
                habitId: habitId,
                memberId: memberId,
                date: date,
                status: status,
                value: value,
                note: note,
                clientTime: clientTime,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String habitId,
                required String memberId,
                required String date,
                required String status,
                Value<double?> value = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime clientTime,
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitLogRowsCompanion.insert(
                eventId: eventId,
                habitId: habitId,
                memberId: memberId,
                date: date,
                status: status,
                value: value,
                note: note,
                clientTime: clientTime,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HabitLogRowsTable, HabitLogRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HabitLogRowsTable,
                    HabitLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitLogRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitLogRowsTable,
      HabitLogRow,
      $$HabitLogRowsTableFilterComposer,
      $$HabitLogRowsTableOrderingComposer,
      $$HabitLogRowsTableAnnotationComposer,
      $$HabitLogRowsTableCreateCompanionBuilder,
      $$HabitLogRowsTableUpdateCompanionBuilder,
      (
        HabitLogRow,
        BaseReferences<_$AppDatabase, $HabitLogRowsTable, HabitLogRow>,
      ),
      HabitLogRow,
      PrefetchHooks Function()
    >;
typedef $$DailyNoteRowsTableCreateCompanionBuilder =
    DailyNoteRowsCompanion Function({
      required String noteId,
      required String memberId,
      required String date,
      Value<String?> mood,
      required String note,
      Value<int> version,
      required DateTime clientTime,
      Value<int> rowid,
    });
typedef $$DailyNoteRowsTableUpdateCompanionBuilder =
    DailyNoteRowsCompanion Function({
      Value<String> noteId,
      Value<String> memberId,
      Value<String> date,
      Value<String?> mood,
      Value<String> note,
      Value<int> version,
      Value<DateTime> clientTime,
      Value<int> rowid,
    });

class $$DailyNoteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyNoteRowsTable> {
  $$DailyNoteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientTime => $composableBuilder(
    column: $table.clientTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyNoteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyNoteRowsTable> {
  $$DailyNoteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientTime => $composableBuilder(
    column: $table.clientTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyNoteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyNoteRowsTable> {
  $$DailyNoteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get clientTime => $composableBuilder(
    column: $table.clientTime,
    builder: (column) => column,
  );
}

class $$DailyNoteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyNoteRowsTable,
          DailyNoteRow,
          $$DailyNoteRowsTableFilterComposer,
          $$DailyNoteRowsTableOrderingComposer,
          $$DailyNoteRowsTableAnnotationComposer,
          $$DailyNoteRowsTableCreateCompanionBuilder,
          $$DailyNoteRowsTableUpdateCompanionBuilder,
          (
            DailyNoteRow,
            BaseReferences<_$AppDatabase, $DailyNoteRowsTable, DailyNoteRow>,
          ),
          DailyNoteRow,
          PrefetchHooks Function()
        > {
  $$DailyNoteRowsTableTableManager(_$AppDatabase db, $DailyNoteRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyNoteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyNoteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyNoteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> clientTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyNoteRowsCompanion(
                noteId: noteId,
                memberId: memberId,
                date: date,
                mood: mood,
                note: note,
                version: version,
                clientTime: clientTime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                required String memberId,
                required String date,
                Value<String?> mood = const Value.absent(),
                required String note,
                Value<int> version = const Value.absent(),
                required DateTime clientTime,
                Value<int> rowid = const Value.absent(),
              }) => DailyNoteRowsCompanion.insert(
                noteId: noteId,
                memberId: memberId,
                date: date,
                mood: mood,
                note: note,
                version: version,
                clientTime: clientTime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyNoteRowsTable, DailyNoteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyNoteRowsTable,
                    DailyNoteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyNoteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyNoteRowsTable,
      DailyNoteRow,
      $$DailyNoteRowsTableFilterComposer,
      $$DailyNoteRowsTableOrderingComposer,
      $$DailyNoteRowsTableAnnotationComposer,
      $$DailyNoteRowsTableCreateCompanionBuilder,
      $$DailyNoteRowsTableUpdateCompanionBuilder,
      (
        DailyNoteRow,
        BaseReferences<_$AppDatabase, $DailyNoteRowsTable, DailyNoteRow>,
      ),
      DailyNoteRow,
      PrefetchHooks Function()
    >;
typedef $$MemberRowsTableCreateCompanionBuilder =
    MemberRowsCompanion Function({
      required String memberId,
      required String email,
      required String displayName,
      Value<String> role,
      Value<String> status,
      required DateTime joinedAt,
      Value<DateTime?> removedAt,
      Value<int> rowid,
    });
typedef $$MemberRowsTableUpdateCompanionBuilder =
    MemberRowsCompanion Function({
      Value<String> memberId,
      Value<String> email,
      Value<String> displayName,
      Value<String> role,
      Value<String> status,
      Value<DateTime> joinedAt,
      Value<DateTime?> removedAt,
      Value<int> rowid,
    });

class $$MemberRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MemberRowsTable> {
  $$MemberRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get removedAt => $composableBuilder(
    column: $table.removedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemberRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MemberRowsTable> {
  $$MemberRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get removedAt => $composableBuilder(
    column: $table.removedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemberRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemberRowsTable> {
  $$MemberRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get removedAt =>
      $composableBuilder(column: $table.removedAt, builder: (column) => column);
}

class $$MemberRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemberRowsTable,
          MemberRow,
          $$MemberRowsTableFilterComposer,
          $$MemberRowsTableOrderingComposer,
          $$MemberRowsTableAnnotationComposer,
          $$MemberRowsTableCreateCompanionBuilder,
          $$MemberRowsTableUpdateCompanionBuilder,
          (
            MemberRow,
            BaseReferences<_$AppDatabase, $MemberRowsTable, MemberRow>,
          ),
          MemberRow,
          PrefetchHooks Function()
        > {
  $$MemberRowsTableTableManager(_$AppDatabase db, $MemberRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemberRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemberRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemberRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> memberId = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> joinedAt = const Value.absent(),
                Value<DateTime?> removedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemberRowsCompanion(
                memberId: memberId,
                email: email,
                displayName: displayName,
                role: role,
                status: status,
                joinedAt: joinedAt,
                removedAt: removedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String memberId,
                required String email,
                required String displayName,
                Value<String> role = const Value.absent(),
                Value<String> status = const Value.absent(),
                required DateTime joinedAt,
                Value<DateTime?> removedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemberRowsCompanion.insert(
                memberId: memberId,
                email: email,
                displayName: displayName,
                role: role,
                status: status,
                joinedAt: joinedAt,
                removedAt: removedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemberRowsTable, MemberRow>(table),
                  BaseReferences<_$AppDatabase, $MemberRowsTable, MemberRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemberRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemberRowsTable,
      MemberRow,
      $$MemberRowsTableFilterComposer,
      $$MemberRowsTableOrderingComposer,
      $$MemberRowsTableAnnotationComposer,
      $$MemberRowsTableCreateCompanionBuilder,
      $$MemberRowsTableUpdateCompanionBuilder,
      (MemberRow, BaseReferences<_$AppDatabase, $MemberRowsTable, MemberRow>),
      MemberRow,
      PrefetchHooks Function()
    >;
typedef $$InviteRowsTableCreateCompanionBuilder =
    InviteRowsCompanion Function({
      required String inviteId,
      required String tokenHash,
      required String createdBy,
      required DateTime expiresAt,
      Value<int> maxUses,
      Value<int> uses,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$InviteRowsTableUpdateCompanionBuilder =
    InviteRowsCompanion Function({
      Value<String> inviteId,
      Value<String> tokenHash,
      Value<String> createdBy,
      Value<DateTime> expiresAt,
      Value<int> maxUses,
      Value<int> uses,
      Value<String> status,
      Value<int> rowid,
    });

class $$InviteRowsTableFilterComposer
    extends Composer<_$AppDatabase, $InviteRowsTable> {
  $$InviteRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get inviteId => $composableBuilder(
    column: $table.inviteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxUses => $composableBuilder(
    column: $table.maxUses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InviteRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $InviteRowsTable> {
  $$InviteRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get inviteId => $composableBuilder(
    column: $table.inviteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxUses => $composableBuilder(
    column: $table.maxUses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InviteRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InviteRowsTable> {
  $$InviteRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get inviteId =>
      $composableBuilder(column: $table.inviteId, builder: (column) => column);

  GeneratedColumn<String> get tokenHash =>
      $composableBuilder(column: $table.tokenHash, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get maxUses =>
      $composableBuilder(column: $table.maxUses, builder: (column) => column);

  GeneratedColumn<int> get uses =>
      $composableBuilder(column: $table.uses, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$InviteRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InviteRowsTable,
          InviteRow,
          $$InviteRowsTableFilterComposer,
          $$InviteRowsTableOrderingComposer,
          $$InviteRowsTableAnnotationComposer,
          $$InviteRowsTableCreateCompanionBuilder,
          $$InviteRowsTableUpdateCompanionBuilder,
          (
            InviteRow,
            BaseReferences<_$AppDatabase, $InviteRowsTable, InviteRow>,
          ),
          InviteRow,
          PrefetchHooks Function()
        > {
  $$InviteRowsTableTableManager(_$AppDatabase db, $InviteRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InviteRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InviteRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InviteRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> inviteId = const Value.absent(),
                Value<String> tokenHash = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<int> maxUses = const Value.absent(),
                Value<int> uses = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InviteRowsCompanion(
                inviteId: inviteId,
                tokenHash: tokenHash,
                createdBy: createdBy,
                expiresAt: expiresAt,
                maxUses: maxUses,
                uses: uses,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String inviteId,
                required String tokenHash,
                required String createdBy,
                required DateTime expiresAt,
                Value<int> maxUses = const Value.absent(),
                Value<int> uses = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InviteRowsCompanion.insert(
                inviteId: inviteId,
                tokenHash: tokenHash,
                createdBy: createdBy,
                expiresAt: expiresAt,
                maxUses: maxUses,
                uses: uses,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InviteRowsTable, InviteRow>(table),
                  BaseReferences<_$AppDatabase, $InviteRowsTable, InviteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InviteRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InviteRowsTable,
      InviteRow,
      $$InviteRowsTableFilterComposer,
      $$InviteRowsTableOrderingComposer,
      $$InviteRowsTableAnnotationComposer,
      $$InviteRowsTableCreateCompanionBuilder,
      $$InviteRowsTableUpdateCompanionBuilder,
      (InviteRow, BaseReferences<_$AppDatabase, $InviteRowsTable, InviteRow>),
      InviteRow,
      PrefetchHooks Function()
    >;
typedef $$GoalRowsTableCreateCompanionBuilder =
    GoalRowsCompanion Function({
      required String goalId,
      required String memberId,
      Value<String?> habitId,
      required String startDate,
      required String endDate,
      required double targetRate,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$GoalRowsTableUpdateCompanionBuilder =
    GoalRowsCompanion Function({
      Value<String> goalId,
      Value<String> memberId,
      Value<String?> habitId,
      Value<String> startDate,
      Value<String> endDate,
      Value<double> targetRate,
      Value<String> status,
      Value<int> rowid,
    });

class $$GoalRowsTableFilterComposer
    extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetRate => $composableBuilder(
    column: $table.targetRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get goalId => $composableBuilder(
    column: $table.goalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetRate => $composableBuilder(
    column: $table.targetRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalRowsTable> {
  $$GoalRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get habitId =>
      $composableBuilder(column: $table.habitId, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<double> get targetRate => $composableBuilder(
    column: $table.targetRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$GoalRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalRowsTable,
          GoalRow,
          $$GoalRowsTableFilterComposer,
          $$GoalRowsTableOrderingComposer,
          $$GoalRowsTableAnnotationComposer,
          $$GoalRowsTableCreateCompanionBuilder,
          $$GoalRowsTableUpdateCompanionBuilder,
          (GoalRow, BaseReferences<_$AppDatabase, $GoalRowsTable, GoalRow>),
          GoalRow,
          PrefetchHooks Function()
        > {
  $$GoalRowsTableTableManager(_$AppDatabase db, $GoalRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> goalId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String?> habitId = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<double> targetRate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalRowsCompanion(
                goalId: goalId,
                memberId: memberId,
                habitId: habitId,
                startDate: startDate,
                endDate: endDate,
                targetRate: targetRate,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String goalId,
                required String memberId,
                Value<String?> habitId = const Value.absent(),
                required String startDate,
                required String endDate,
                required double targetRate,
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalRowsCompanion.insert(
                goalId: goalId,
                memberId: memberId,
                habitId: habitId,
                startDate: startDate,
                endDate: endDate,
                targetRate: targetRate,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalRowsTable, GoalRow>(table),
                  BaseReferences<_$AppDatabase, $GoalRowsTable, GoalRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalRowsTable,
      GoalRow,
      $$GoalRowsTableFilterComposer,
      $$GoalRowsTableOrderingComposer,
      $$GoalRowsTableAnnotationComposer,
      $$GoalRowsTableCreateCompanionBuilder,
      $$GoalRowsTableUpdateCompanionBuilder,
      (GoalRow, BaseReferences<_$AppDatabase, $GoalRowsTable, GoalRow>),
      GoalRow,
      PrefetchHooks Function()
    >;
typedef $$SettingRowsTableCreateCompanionBuilder =
    SettingRowsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingRowsTableUpdateCompanionBuilder =
    SettingRowsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingRowsTable,
          SettingRow,
          $$SettingRowsTableFilterComposer,
          $$SettingRowsTableOrderingComposer,
          $$SettingRowsTableAnnotationComposer,
          $$SettingRowsTableCreateCompanionBuilder,
          $$SettingRowsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingRowsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingRowsTableTableManager(_$AppDatabase db, $SettingRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingRowsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingRowsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingRowsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingRowsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingRowsTable,
      SettingRow,
      $$SettingRowsTableFilterComposer,
      $$SettingRowsTableOrderingComposer,
      $$SettingRowsTableAnnotationComposer,
      $$SettingRowsTableCreateCompanionBuilder,
      $$SettingRowsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $SettingRowsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$SyncQueueRowsTableCreateCompanionBuilder =
    SyncQueueRowsCompanion Function({
      Value<int> id,
      required String entityType,
      required String entityId,
      required String operation,
      required String payload,
      Value<int> attempts,
      Value<String?> lastError,
      required DateTime createdAt,
    });
typedef $$SyncQueueRowsTableUpdateCompanionBuilder =
    SyncQueueRowsCompanion Function({
      Value<int> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> operation,
      Value<String> payload,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime> createdAt,
    });

class $$SyncQueueRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueRowsTable> {
  $$SyncQueueRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncQueueRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueRowsTable> {
  $$SyncQueueRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncQueueRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueRowsTable> {
  $$SyncQueueRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncQueueRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncQueueRowsTable,
          SyncQueueRow,
          $$SyncQueueRowsTableFilterComposer,
          $$SyncQueueRowsTableOrderingComposer,
          $$SyncQueueRowsTableAnnotationComposer,
          $$SyncQueueRowsTableCreateCompanionBuilder,
          $$SyncQueueRowsTableUpdateCompanionBuilder,
          (
            SyncQueueRow,
            BaseReferences<_$AppDatabase, $SyncQueueRowsTable, SyncQueueRow>,
          ),
          SyncQueueRow,
          PrefetchHooks Function()
        > {
  $$SyncQueueRowsTableTableManager(_$AppDatabase db, $SyncQueueRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncQueueRowsCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payload: payload,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entityType,
                required String entityId,
                required String operation,
                required String payload,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime createdAt,
              }) => SyncQueueRowsCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payload: payload,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncQueueRowsTable, SyncQueueRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncQueueRowsTable,
                    SyncQueueRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncQueueRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncQueueRowsTable,
      SyncQueueRow,
      $$SyncQueueRowsTableFilterComposer,
      $$SyncQueueRowsTableOrderingComposer,
      $$SyncQueueRowsTableAnnotationComposer,
      $$SyncQueueRowsTableCreateCompanionBuilder,
      $$SyncQueueRowsTableUpdateCompanionBuilder,
      (
        SyncQueueRow,
        BaseReferences<_$AppDatabase, $SyncQueueRowsTable, SyncQueueRow>,
      ),
      SyncQueueRow,
      PrefetchHooks Function()
    >;
typedef $$ReportSnapshotRowsTableCreateCompanionBuilder =
    ReportSnapshotRowsCompanion Function({
      required String id,
      required String kind,
      required String rangeStart,
      required String rangeEnd,
      required String memberId,
      required String payload,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ReportSnapshotRowsTableUpdateCompanionBuilder =
    ReportSnapshotRowsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> rangeStart,
      Value<String> rangeEnd,
      Value<String> memberId,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ReportSnapshotRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ReportSnapshotRowsTable> {
  $$ReportSnapshotRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReportSnapshotRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReportSnapshotRowsTable> {
  $$ReportSnapshotRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rangeEnd => $composableBuilder(
    column: $table.rangeEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReportSnapshotRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReportSnapshotRowsTable> {
  $$ReportSnapshotRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get rangeStart => $composableBuilder(
    column: $table.rangeStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rangeEnd =>
      $composableBuilder(column: $table.rangeEnd, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ReportSnapshotRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReportSnapshotRowsTable,
          ReportSnapshotRow,
          $$ReportSnapshotRowsTableFilterComposer,
          $$ReportSnapshotRowsTableOrderingComposer,
          $$ReportSnapshotRowsTableAnnotationComposer,
          $$ReportSnapshotRowsTableCreateCompanionBuilder,
          $$ReportSnapshotRowsTableUpdateCompanionBuilder,
          (
            ReportSnapshotRow,
            BaseReferences<
              _$AppDatabase,
              $ReportSnapshotRowsTable,
              ReportSnapshotRow
            >,
          ),
          ReportSnapshotRow,
          PrefetchHooks Function()
        > {
  $$ReportSnapshotRowsTableTableManager(
    _$AppDatabase db,
    $ReportSnapshotRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReportSnapshotRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReportSnapshotRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReportSnapshotRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> rangeStart = const Value.absent(),
                Value<String> rangeEnd = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportSnapshotRowsCompanion(
                id: id,
                kind: kind,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                memberId: memberId,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String rangeStart,
                required String rangeEnd,
                required String memberId,
                required String payload,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ReportSnapshotRowsCompanion.insert(
                id: id,
                kind: kind,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                memberId: memberId,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReportSnapshotRowsTable, ReportSnapshotRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ReportSnapshotRowsTable,
                    ReportSnapshotRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReportSnapshotRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReportSnapshotRowsTable,
      ReportSnapshotRow,
      $$ReportSnapshotRowsTableFilterComposer,
      $$ReportSnapshotRowsTableOrderingComposer,
      $$ReportSnapshotRowsTableAnnotationComposer,
      $$ReportSnapshotRowsTableCreateCompanionBuilder,
      $$ReportSnapshotRowsTableUpdateCompanionBuilder,
      (
        ReportSnapshotRow,
        BaseReferences<
          _$AppDatabase,
          $ReportSnapshotRowsTable,
          ReportSnapshotRow
        >,
      ),
      ReportSnapshotRow,
      PrefetchHooks Function()
    >;
typedef $$SyncCursorRowsTableCreateCompanionBuilder =
    SyncCursorRowsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SyncCursorRowsTableUpdateCompanionBuilder =
    SyncCursorRowsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SyncCursorRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCursorRowsTable> {
  $$SyncCursorRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCursorRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCursorRowsTable> {
  $$SyncCursorRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCursorRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCursorRowsTable> {
  $$SyncCursorRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncCursorRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCursorRowsTable,
          SyncCursorRow,
          $$SyncCursorRowsTableFilterComposer,
          $$SyncCursorRowsTableOrderingComposer,
          $$SyncCursorRowsTableAnnotationComposer,
          $$SyncCursorRowsTableCreateCompanionBuilder,
          $$SyncCursorRowsTableUpdateCompanionBuilder,
          (
            SyncCursorRow,
            BaseReferences<_$AppDatabase, $SyncCursorRowsTable, SyncCursorRow>,
          ),
          SyncCursorRow,
          PrefetchHooks Function()
        > {
  $$SyncCursorRowsTableTableManager(
    _$AppDatabase db,
    $SyncCursorRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCursorRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCursorRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCursorRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  SyncCursorRowsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorRowsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncCursorRowsTable, SyncCursorRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncCursorRowsTable,
                    SyncCursorRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCursorRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCursorRowsTable,
      SyncCursorRow,
      $$SyncCursorRowsTableFilterComposer,
      $$SyncCursorRowsTableOrderingComposer,
      $$SyncCursorRowsTableAnnotationComposer,
      $$SyncCursorRowsTableCreateCompanionBuilder,
      $$SyncCursorRowsTableUpdateCompanionBuilder,
      (
        SyncCursorRow,
        BaseReferences<_$AppDatabase, $SyncCursorRowsTable, SyncCursorRow>,
      ),
      SyncCursorRow,
      PrefetchHooks Function()
    >;
typedef $$AuditRowsTableCreateCompanionBuilder =
    AuditRowsCompanion Function({
      required String auditId,
      required String actorMemberId,
      required String action,
      required String entityId,
      required DateTime timestamp,
      Value<String?> details,
      Value<int> rowid,
    });
typedef $$AuditRowsTableUpdateCompanionBuilder =
    AuditRowsCompanion Function({
      Value<String> auditId,
      Value<String> actorMemberId,
      Value<String> action,
      Value<String> entityId,
      Value<DateTime> timestamp,
      Value<String?> details,
      Value<int> rowid,
    });

class $$AuditRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AuditRowsTable> {
  $$AuditRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get auditId => $composableBuilder(
    column: $table.auditId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorMemberId => $composableBuilder(
    column: $table.actorMemberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditRowsTable> {
  $$AuditRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get auditId => $composableBuilder(
    column: $table.auditId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorMemberId => $composableBuilder(
    column: $table.actorMemberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditRowsTable> {
  $$AuditRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get auditId =>
      $composableBuilder(column: $table.auditId, builder: (column) => column);

  GeneratedColumn<String> get actorMemberId => $composableBuilder(
    column: $table.actorMemberId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);
}

class $$AuditRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditRowsTable,
          AuditRow,
          $$AuditRowsTableFilterComposer,
          $$AuditRowsTableOrderingComposer,
          $$AuditRowsTableAnnotationComposer,
          $$AuditRowsTableCreateCompanionBuilder,
          $$AuditRowsTableUpdateCompanionBuilder,
          (AuditRow, BaseReferences<_$AppDatabase, $AuditRowsTable, AuditRow>),
          AuditRow,
          PrefetchHooks Function()
        > {
  $$AuditRowsTableTableManager(_$AppDatabase db, $AuditRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> auditId = const Value.absent(),
                Value<String> actorMemberId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditRowsCompanion(
                auditId: auditId,
                actorMemberId: actorMemberId,
                action: action,
                entityId: entityId,
                timestamp: timestamp,
                details: details,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String auditId,
                required String actorMemberId,
                required String action,
                required String entityId,
                required DateTime timestamp,
                Value<String?> details = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditRowsCompanion.insert(
                auditId: auditId,
                actorMemberId: actorMemberId,
                action: action,
                entityId: entityId,
                timestamp: timestamp,
                details: details,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditRowsTable, AuditRow>(table),
                  BaseReferences<_$AppDatabase, $AuditRowsTable, AuditRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditRowsTable,
      AuditRow,
      $$AuditRowsTableFilterComposer,
      $$AuditRowsTableOrderingComposer,
      $$AuditRowsTableAnnotationComposer,
      $$AuditRowsTableCreateCompanionBuilder,
      $$AuditRowsTableUpdateCompanionBuilder,
      (AuditRow, BaseReferences<_$AppDatabase, $AuditRowsTable, AuditRow>),
      AuditRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HabitRowsTableTableManager get habitRows =>
      $$HabitRowsTableTableManager(_db, _db.habitRows);
  $$HabitLogRowsTableTableManager get habitLogRows =>
      $$HabitLogRowsTableTableManager(_db, _db.habitLogRows);
  $$DailyNoteRowsTableTableManager get dailyNoteRows =>
      $$DailyNoteRowsTableTableManager(_db, _db.dailyNoteRows);
  $$MemberRowsTableTableManager get memberRows =>
      $$MemberRowsTableTableManager(_db, _db.memberRows);
  $$InviteRowsTableTableManager get inviteRows =>
      $$InviteRowsTableTableManager(_db, _db.inviteRows);
  $$GoalRowsTableTableManager get goalRows =>
      $$GoalRowsTableTableManager(_db, _db.goalRows);
  $$SettingRowsTableTableManager get settingRows =>
      $$SettingRowsTableTableManager(_db, _db.settingRows);
  $$SyncQueueRowsTableTableManager get syncQueueRows =>
      $$SyncQueueRowsTableTableManager(_db, _db.syncQueueRows);
  $$ReportSnapshotRowsTableTableManager get reportSnapshotRows =>
      $$ReportSnapshotRowsTableTableManager(_db, _db.reportSnapshotRows);
  $$SyncCursorRowsTableTableManager get syncCursorRows =>
      $$SyncCursorRowsTableTableManager(_db, _db.syncCursorRows);
  $$AuditRowsTableTableManager get auditRows =>
      $$AuditRowsTableTableManager(_db, _db.auditRows);
}
