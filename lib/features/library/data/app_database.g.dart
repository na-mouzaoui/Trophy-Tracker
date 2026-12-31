// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $GamesTable extends Games with TableInfo<$GamesTable, GameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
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
  static const VerificationMeta _platformMeta = const VerificationMeta(
    'platform',
  );
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [slug, title, platform, image, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'games';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slug};
  @override
  GameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameRow(
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $GamesTable createAlias(String alias) {
    return $GamesTable(attachedDatabase, alias);
  }
}

class GameRow extends DataClass implements Insertable<GameRow> {
  final String slug;
  final String title;
  final String platform;
  final String? image;
  final DateTime addedAt;
  const GameRow({
    required this.slug,
    required this.title,
    required this.platform,
    this.image,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slug'] = Variable<String>(slug);
    map['title'] = Variable<String>(title);
    map['platform'] = Variable<String>(platform);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  GamesCompanion toCompanion(bool nullToAbsent) {
    return GamesCompanion(
      slug: Value(slug),
      title: Value(title),
      platform: Value(platform),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      addedAt: Value(addedAt),
    );
  }

  factory GameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameRow(
      slug: serializer.fromJson<String>(json['slug']),
      title: serializer.fromJson<String>(json['title']),
      platform: serializer.fromJson<String>(json['platform']),
      image: serializer.fromJson<String?>(json['image']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slug': serializer.toJson<String>(slug),
      'title': serializer.toJson<String>(title),
      'platform': serializer.toJson<String>(platform),
      'image': serializer.toJson<String?>(image),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  GameRow copyWith({
    String? slug,
    String? title,
    String? platform,
    Value<String?> image = const Value.absent(),
    DateTime? addedAt,
  }) => GameRow(
    slug: slug ?? this.slug,
    title: title ?? this.title,
    platform: platform ?? this.platform,
    image: image.present ? image.value : this.image,
    addedAt: addedAt ?? this.addedAt,
  );
  GameRow copyWithCompanion(GamesCompanion data) {
    return GameRow(
      slug: data.slug.present ? data.slug.value : this.slug,
      title: data.title.present ? data.title.value : this.title,
      platform: data.platform.present ? data.platform.value : this.platform,
      image: data.image.present ? data.image.value : this.image,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameRow(')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('platform: $platform, ')
          ..write('image: $image, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(slug, title, platform, image, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameRow &&
          other.slug == this.slug &&
          other.title == this.title &&
          other.platform == this.platform &&
          other.image == this.image &&
          other.addedAt == this.addedAt);
}

class GamesCompanion extends UpdateCompanion<GameRow> {
  final Value<String> slug;
  final Value<String> title;
  final Value<String> platform;
  final Value<String?> image;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const GamesCompanion({
    this.slug = const Value.absent(),
    this.title = const Value.absent(),
    this.platform = const Value.absent(),
    this.image = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GamesCompanion.insert({
    required String slug,
    required String title,
    required String platform,
    this.image = const Value.absent(),
    required DateTime addedAt,
    this.rowid = const Value.absent(),
  }) : slug = Value(slug),
       title = Value(title),
       platform = Value(platform),
       addedAt = Value(addedAt);
  static Insertable<GameRow> custom({
    Expression<String>? slug,
    Expression<String>? title,
    Expression<String>? platform,
    Expression<String>? image,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (slug != null) 'slug': slug,
      if (title != null) 'title': title,
      if (platform != null) 'platform': platform,
      if (image != null) 'image': image,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GamesCompanion copyWith({
    Value<String>? slug,
    Value<String>? title,
    Value<String>? platform,
    Value<String?>? image,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return GamesCompanion(
      slug: slug ?? this.slug,
      title: title ?? this.title,
      platform: platform ?? this.platform,
      image: image ?? this.image,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GamesCompanion(')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('platform: $platform, ')
          ..write('image: $image, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrophyGroupsTable extends TrophyGroups
    with TableInfo<$TrophyGroupsTable, TrophyGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrophyGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameSlugMeta = const VerificationMeta(
    'gameSlug',
  );
  @override
  late final GeneratedColumn<String> gameSlug = GeneratedColumn<String>(
    'game_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES games (slug) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDlcMeta = const VerificationMeta('isDlc');
  @override
  late final GeneratedColumn<bool> isDlc = GeneratedColumn<bool>(
    'is_dlc',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dlc" IN (0, 1))',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    gameSlug,
    groupId,
    name,
    isDlc,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trophy_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrophyGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_slug')) {
      context.handle(
        _gameSlugMeta,
        gameSlug.isAcceptableOrUnknown(data['game_slug']!, _gameSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_gameSlugMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_dlc')) {
      context.handle(
        _isDlcMeta,
        isDlc.isAcceptableOrUnknown(data['is_dlc']!, _isDlcMeta),
      );
    } else if (isInserting) {
      context.missing(_isDlcMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameSlug, groupId};
  @override
  TrophyGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrophyGroupRow(
      gameSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_slug'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isDlc: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dlc'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TrophyGroupsTable createAlias(String alias) {
    return $TrophyGroupsTable(attachedDatabase, alias);
  }
}

class TrophyGroupRow extends DataClass implements Insertable<TrophyGroupRow> {
  final String gameSlug;
  final String groupId;
  final String name;
  final bool isDlc;
  final int position;
  const TrophyGroupRow({
    required this.gameSlug,
    required this.groupId,
    required this.name,
    required this.isDlc,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_slug'] = Variable<String>(gameSlug);
    map['group_id'] = Variable<String>(groupId);
    map['name'] = Variable<String>(name);
    map['is_dlc'] = Variable<bool>(isDlc);
    map['position'] = Variable<int>(position);
    return map;
  }

  TrophyGroupsCompanion toCompanion(bool nullToAbsent) {
    return TrophyGroupsCompanion(
      gameSlug: Value(gameSlug),
      groupId: Value(groupId),
      name: Value(name),
      isDlc: Value(isDlc),
      position: Value(position),
    );
  }

  factory TrophyGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrophyGroupRow(
      gameSlug: serializer.fromJson<String>(json['gameSlug']),
      groupId: serializer.fromJson<String>(json['groupId']),
      name: serializer.fromJson<String>(json['name']),
      isDlc: serializer.fromJson<bool>(json['isDlc']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameSlug': serializer.toJson<String>(gameSlug),
      'groupId': serializer.toJson<String>(groupId),
      'name': serializer.toJson<String>(name),
      'isDlc': serializer.toJson<bool>(isDlc),
      'position': serializer.toJson<int>(position),
    };
  }

  TrophyGroupRow copyWith({
    String? gameSlug,
    String? groupId,
    String? name,
    bool? isDlc,
    int? position,
  }) => TrophyGroupRow(
    gameSlug: gameSlug ?? this.gameSlug,
    groupId: groupId ?? this.groupId,
    name: name ?? this.name,
    isDlc: isDlc ?? this.isDlc,
    position: position ?? this.position,
  );
  TrophyGroupRow copyWithCompanion(TrophyGroupsCompanion data) {
    return TrophyGroupRow(
      gameSlug: data.gameSlug.present ? data.gameSlug.value : this.gameSlug,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      isDlc: data.isDlc.present ? data.isDlc.value : this.isDlc,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrophyGroupRow(')
          ..write('gameSlug: $gameSlug, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('isDlc: $isDlc, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gameSlug, groupId, name, isDlc, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrophyGroupRow &&
          other.gameSlug == this.gameSlug &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.isDlc == this.isDlc &&
          other.position == this.position);
}

class TrophyGroupsCompanion extends UpdateCompanion<TrophyGroupRow> {
  final Value<String> gameSlug;
  final Value<String> groupId;
  final Value<String> name;
  final Value<bool> isDlc;
  final Value<int> position;
  final Value<int> rowid;
  const TrophyGroupsCompanion({
    this.gameSlug = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.isDlc = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrophyGroupsCompanion.insert({
    required String gameSlug,
    required String groupId,
    required String name,
    required bool isDlc,
    required int position,
    this.rowid = const Value.absent(),
  }) : gameSlug = Value(gameSlug),
       groupId = Value(groupId),
       name = Value(name),
       isDlc = Value(isDlc),
       position = Value(position);
  static Insertable<TrophyGroupRow> custom({
    Expression<String>? gameSlug,
    Expression<String>? groupId,
    Expression<String>? name,
    Expression<bool>? isDlc,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameSlug != null) 'game_slug': gameSlug,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (isDlc != null) 'is_dlc': isDlc,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrophyGroupsCompanion copyWith({
    Value<String>? gameSlug,
    Value<String>? groupId,
    Value<String>? name,
    Value<bool>? isDlc,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return TrophyGroupsCompanion(
      gameSlug: gameSlug ?? this.gameSlug,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      isDlc: isDlc ?? this.isDlc,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameSlug.present) {
      map['game_slug'] = Variable<String>(gameSlug.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isDlc.present) {
      map['is_dlc'] = Variable<bool>(isDlc.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrophyGroupsCompanion(')
          ..write('gameSlug: $gameSlug, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('isDlc: $isDlc, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrophiesTable extends Trophies
    with TableInfo<$TrophiesTable, TrophyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrophiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameSlugMeta = const VerificationMeta(
    'gameSlug',
  );
  @override
  late final GeneratedColumn<String> gameSlug = GeneratedColumn<String>(
    'game_slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES games (slug) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
  );
  static const VerificationMeta _rarityMeta = const VerificationMeta('rarity');
  @override
  late final GeneratedColumn<double> rarity = GeneratedColumn<double>(
    'rarity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _earnedAtMeta = const VerificationMeta(
    'earnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> earnedAt = GeneratedColumn<DateTime>(
    'earned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    gameSlug,
    id,
    groupId,
    name,
    nameEn,
    description,
    type,
    icon,
    hidden,
    rarity,
    position,
    earnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trophies';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrophyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_slug')) {
      context.handle(
        _gameSlugMeta,
        gameSlug.isAcceptableOrUnknown(data['game_slug']!, _gameSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_gameSlugMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    } else if (isInserting) {
      context.missing(_hiddenMeta);
    }
    if (data.containsKey('rarity')) {
      context.handle(
        _rarityMeta,
        rarity.isAcceptableOrUnknown(data['rarity']!, _rarityMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('earned_at')) {
      context.handle(
        _earnedAtMeta,
        earnedAt.isAcceptableOrUnknown(data['earned_at']!, _earnedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameSlug, id};
  @override
  TrophyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrophyRow(
      gameSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_slug'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
      rarity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rarity'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      earnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}earned_at'],
      ),
    );
  }

  @override
  $TrophiesTable createAlias(String alias) {
    return $TrophiesTable(attachedDatabase, alias);
  }
}

class TrophyRow extends DataClass implements Insertable<TrophyRow> {
  final String gameSlug;
  final String id;
  final String groupId;
  final String name;
  final String? nameEn;
  final String description;
  final String type;
  final String? icon;
  final bool hidden;
  final double? rarity;
  final int position;
  final DateTime? earnedAt;
  const TrophyRow({
    required this.gameSlug,
    required this.id,
    required this.groupId,
    required this.name,
    this.nameEn,
    required this.description,
    required this.type,
    this.icon,
    required this.hidden,
    this.rarity,
    required this.position,
    this.earnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_slug'] = Variable<String>(gameSlug);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || nameEn != null) {
      map['name_en'] = Variable<String>(nameEn);
    }
    map['description'] = Variable<String>(description);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['hidden'] = Variable<bool>(hidden);
    if (!nullToAbsent || rarity != null) {
      map['rarity'] = Variable<double>(rarity);
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || earnedAt != null) {
      map['earned_at'] = Variable<DateTime>(earnedAt);
    }
    return map;
  }

  TrophiesCompanion toCompanion(bool nullToAbsent) {
    return TrophiesCompanion(
      gameSlug: Value(gameSlug),
      id: Value(id),
      groupId: Value(groupId),
      name: Value(name),
      nameEn: nameEn == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEn),
      description: Value(description),
      type: Value(type),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      hidden: Value(hidden),
      rarity: rarity == null && nullToAbsent
          ? const Value.absent()
          : Value(rarity),
      position: Value(position),
      earnedAt: earnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(earnedAt),
    );
  }

  factory TrophyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrophyRow(
      gameSlug: serializer.fromJson<String>(json['gameSlug']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      name: serializer.fromJson<String>(json['name']),
      nameEn: serializer.fromJson<String?>(json['nameEn']),
      description: serializer.fromJson<String>(json['description']),
      type: serializer.fromJson<String>(json['type']),
      icon: serializer.fromJson<String?>(json['icon']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      rarity: serializer.fromJson<double?>(json['rarity']),
      position: serializer.fromJson<int>(json['position']),
      earnedAt: serializer.fromJson<DateTime?>(json['earnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameSlug': serializer.toJson<String>(gameSlug),
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'name': serializer.toJson<String>(name),
      'nameEn': serializer.toJson<String?>(nameEn),
      'description': serializer.toJson<String>(description),
      'type': serializer.toJson<String>(type),
      'icon': serializer.toJson<String?>(icon),
      'hidden': serializer.toJson<bool>(hidden),
      'rarity': serializer.toJson<double?>(rarity),
      'position': serializer.toJson<int>(position),
      'earnedAt': serializer.toJson<DateTime?>(earnedAt),
    };
  }

  TrophyRow copyWith({
    String? gameSlug,
    String? id,
    String? groupId,
    String? name,
    Value<String?> nameEn = const Value.absent(),
    String? description,
    String? type,
    Value<String?> icon = const Value.absent(),
    bool? hidden,
    Value<double?> rarity = const Value.absent(),
    int? position,
    Value<DateTime?> earnedAt = const Value.absent(),
  }) => TrophyRow(
    gameSlug: gameSlug ?? this.gameSlug,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    name: name ?? this.name,
    nameEn: nameEn.present ? nameEn.value : this.nameEn,
    description: description ?? this.description,
    type: type ?? this.type,
    icon: icon.present ? icon.value : this.icon,
    hidden: hidden ?? this.hidden,
    rarity: rarity.present ? rarity.value : this.rarity,
    position: position ?? this.position,
    earnedAt: earnedAt.present ? earnedAt.value : this.earnedAt,
  );
  TrophyRow copyWithCompanion(TrophiesCompanion data) {
    return TrophyRow(
      gameSlug: data.gameSlug.present ? data.gameSlug.value : this.gameSlug,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      description: data.description.present
          ? data.description.value
          : this.description,
      type: data.type.present ? data.type.value : this.type,
      icon: data.icon.present ? data.icon.value : this.icon,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      rarity: data.rarity.present ? data.rarity.value : this.rarity,
      position: data.position.present ? data.position.value : this.position,
      earnedAt: data.earnedAt.present ? data.earnedAt.value : this.earnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrophyRow(')
          ..write('gameSlug: $gameSlug, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('nameEn: $nameEn, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('icon: $icon, ')
          ..write('hidden: $hidden, ')
          ..write('rarity: $rarity, ')
          ..write('position: $position, ')
          ..write('earnedAt: $earnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    gameSlug,
    id,
    groupId,
    name,
    nameEn,
    description,
    type,
    icon,
    hidden,
    rarity,
    position,
    earnedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrophyRow &&
          other.gameSlug == this.gameSlug &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.nameEn == this.nameEn &&
          other.description == this.description &&
          other.type == this.type &&
          other.icon == this.icon &&
          other.hidden == this.hidden &&
          other.rarity == this.rarity &&
          other.position == this.position &&
          other.earnedAt == this.earnedAt);
}

class TrophiesCompanion extends UpdateCompanion<TrophyRow> {
  final Value<String> gameSlug;
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> name;
  final Value<String?> nameEn;
  final Value<String> description;
  final Value<String> type;
  final Value<String?> icon;
  final Value<bool> hidden;
  final Value<double?> rarity;
  final Value<int> position;
  final Value<DateTime?> earnedAt;
  final Value<int> rowid;
  const TrophiesCompanion({
    this.gameSlug = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.description = const Value.absent(),
    this.type = const Value.absent(),
    this.icon = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rarity = const Value.absent(),
    this.position = const Value.absent(),
    this.earnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrophiesCompanion.insert({
    required String gameSlug,
    required String id,
    required String groupId,
    required String name,
    this.nameEn = const Value.absent(),
    required String description,
    required String type,
    this.icon = const Value.absent(),
    required bool hidden,
    this.rarity = const Value.absent(),
    required int position,
    this.earnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : gameSlug = Value(gameSlug),
       id = Value(id),
       groupId = Value(groupId),
       name = Value(name),
       description = Value(description),
       type = Value(type),
       hidden = Value(hidden),
       position = Value(position);
  static Insertable<TrophyRow> custom({
    Expression<String>? gameSlug,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? name,
    Expression<String>? nameEn,
    Expression<String>? description,
    Expression<String>? type,
    Expression<String>? icon,
    Expression<bool>? hidden,
    Expression<double>? rarity,
    Expression<int>? position,
    Expression<DateTime>? earnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameSlug != null) 'game_slug': gameSlug,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (nameEn != null) 'name_en': nameEn,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
      if (icon != null) 'icon': icon,
      if (hidden != null) 'hidden': hidden,
      if (rarity != null) 'rarity': rarity,
      if (position != null) 'position': position,
      if (earnedAt != null) 'earned_at': earnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrophiesCompanion copyWith({
    Value<String>? gameSlug,
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? name,
    Value<String?>? nameEn,
    Value<String>? description,
    Value<String>? type,
    Value<String?>? icon,
    Value<bool>? hidden,
    Value<double?>? rarity,
    Value<int>? position,
    Value<DateTime?>? earnedAt,
    Value<int>? rowid,
  }) {
    return TrophiesCompanion(
      gameSlug: gameSlug ?? this.gameSlug,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      nameEn: nameEn ?? this.nameEn,
      description: description ?? this.description,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      hidden: hidden ?? this.hidden,
      rarity: rarity ?? this.rarity,
      position: position ?? this.position,
      earnedAt: earnedAt ?? this.earnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameSlug.present) {
      map['game_slug'] = Variable<String>(gameSlug.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (rarity.present) {
      map['rarity'] = Variable<double>(rarity.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (earnedAt.present) {
      map['earned_at'] = Variable<DateTime>(earnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrophiesCompanion(')
          ..write('gameSlug: $gameSlug, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('nameEn: $nameEn, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('icon: $icon, ')
          ..write('hidden: $hidden, ')
          ..write('rarity: $rarity, ')
          ..write('position: $position, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuideCacheTable extends GuideCache
    with TableInfo<$GuideCacheTable, GuideCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuideCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameSlugMeta = const VerificationMeta(
    'gameSlug',
  );
  @override
  late final GeneratedColumn<String> gameSlug = GeneratedColumn<String>(
    'game_slug',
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
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [gameSlug, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guide_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuideCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_slug')) {
      context.handle(
        _gameSlugMeta,
        gameSlug.isAcceptableOrUnknown(data['game_slug']!, _gameSlugMeta),
      );
    } else if (isInserting) {
      context.missing(_gameSlugMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameSlug};
  @override
  GuideCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuideCacheRow(
      gameSlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_slug'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $GuideCacheTable createAlias(String alias) {
    return $GuideCacheTable(attachedDatabase, alias);
  }
}

class GuideCacheRow extends DataClass implements Insertable<GuideCacheRow> {
  final String gameSlug;
  final String payload;
  final DateTime fetchedAt;
  const GuideCacheRow({
    required this.gameSlug,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_slug'] = Variable<String>(gameSlug);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  GuideCacheCompanion toCompanion(bool nullToAbsent) {
    return GuideCacheCompanion(
      gameSlug: Value(gameSlug),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory GuideCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuideCacheRow(
      gameSlug: serializer.fromJson<String>(json['gameSlug']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameSlug': serializer.toJson<String>(gameSlug),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  GuideCacheRow copyWith({
    String? gameSlug,
    String? payload,
    DateTime? fetchedAt,
  }) => GuideCacheRow(
    gameSlug: gameSlug ?? this.gameSlug,
    payload: payload ?? this.payload,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  GuideCacheRow copyWithCompanion(GuideCacheCompanion data) {
    return GuideCacheRow(
      gameSlug: data.gameSlug.present ? data.gameSlug.value : this.gameSlug,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuideCacheRow(')
          ..write('gameSlug: $gameSlug, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gameSlug, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuideCacheRow &&
          other.gameSlug == this.gameSlug &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class GuideCacheCompanion extends UpdateCompanion<GuideCacheRow> {
  final Value<String> gameSlug;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const GuideCacheCompanion({
    this.gameSlug = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuideCacheCompanion.insert({
    required String gameSlug,
    required String payload,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : gameSlug = Value(gameSlug),
       payload = Value(payload),
       fetchedAt = Value(fetchedAt);
  static Insertable<GuideCacheRow> custom({
    Expression<String>? gameSlug,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameSlug != null) 'game_slug': gameSlug,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuideCacheCompanion copyWith({
    Value<String>? gameSlug,
    Value<String>? payload,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return GuideCacheCompanion(
      gameSlug: gameSlug ?? this.gameSlug,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameSlug.present) {
      map['game_slug'] = Variable<String>(gameSlug.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuideCacheCompanion(')
          ..write('gameSlug: $gameSlug, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TranslationsTable extends Translations
    with TableInfo<$TranslationsTable, TranslationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translatedTextMeta = const VerificationMeta(
    'translatedText',
  );
  @override
  late final GeneratedColumn<String> translatedText = GeneratedColumn<String>(
    'translated_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cacheKey, translatedText, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranslationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('translated_text')) {
      context.handle(
        _translatedTextMeta,
        translatedText.isAcceptableOrUnknown(
          data['translated_text']!,
          _translatedTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translatedTextMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  TranslationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranslationRow(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      translatedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translated_text'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $TranslationsTable createAlias(String alias) {
    return $TranslationsTable(attachedDatabase, alias);
  }
}

class TranslationRow extends DataClass implements Insertable<TranslationRow> {
  final String cacheKey;
  final String translatedText;
  final DateTime fetchedAt;
  const TranslationRow({
    required this.cacheKey,
    required this.translatedText,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['translated_text'] = Variable<String>(translatedText);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  TranslationsCompanion toCompanion(bool nullToAbsent) {
    return TranslationsCompanion(
      cacheKey: Value(cacheKey),
      translatedText: Value(translatedText),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory TranslationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranslationRow(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      translatedText: serializer.fromJson<String>(json['translatedText']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'translatedText': serializer.toJson<String>(translatedText),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  TranslationRow copyWith({
    String? cacheKey,
    String? translatedText,
    DateTime? fetchedAt,
  }) => TranslationRow(
    cacheKey: cacheKey ?? this.cacheKey,
    translatedText: translatedText ?? this.translatedText,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  TranslationRow copyWithCompanion(TranslationsCompanion data) {
    return TranslationRow(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      translatedText: data.translatedText.present
          ? data.translatedText.value
          : this.translatedText,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranslationRow(')
          ..write('cacheKey: $cacheKey, ')
          ..write('translatedText: $translatedText, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, translatedText, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranslationRow &&
          other.cacheKey == this.cacheKey &&
          other.translatedText == this.translatedText &&
          other.fetchedAt == this.fetchedAt);
}

class TranslationsCompanion extends UpdateCompanion<TranslationRow> {
  final Value<String> cacheKey;
  final Value<String> translatedText;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const TranslationsCompanion({
    this.cacheKey = const Value.absent(),
    this.translatedText = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TranslationsCompanion.insert({
    required String cacheKey,
    required String translatedText,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       translatedText = Value(translatedText),
       fetchedAt = Value(fetchedAt);
  static Insertable<TranslationRow> custom({
    Expression<String>? cacheKey,
    Expression<String>? translatedText,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (translatedText != null) 'translated_text': translatedText,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TranslationsCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? translatedText,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return TranslationsCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      translatedText: translatedText ?? this.translatedText,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (translatedText.present) {
      map['translated_text'] = Variable<String>(translatedText.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationsCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('translatedText: $translatedText, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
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
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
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
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  const AppSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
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

  AppSettingRow copyWith({String? key, String? value}) =>
      AppSettingRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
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
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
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

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GamesTable games = $GamesTable(this);
  late final $TrophyGroupsTable trophyGroups = $TrophyGroupsTable(this);
  late final $TrophiesTable trophies = $TrophiesTable(this);
  late final $GuideCacheTable guideCache = $GuideCacheTable(this);
  late final $TranslationsTable translations = $TranslationsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    games,
    trophyGroups,
    trophies,
    guideCache,
    translations,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'games',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('trophy_groups', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'games',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('trophies', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$GamesTableCreateCompanionBuilder = GamesCompanion Function({
  required String slug,
  required String title,
  required String platform,
  Value<String?> image,
  required DateTime addedAt,
  Value<int> rowid,
});
typedef $$GamesTableUpdateCompanionBuilder = GamesCompanion Function({
  Value<String> slug,
  Value<String> title,
  Value<String> platform,
  Value<String?> image,
  Value<DateTime> addedAt,
  Value<int> rowid,
});

final class $$GamesTableReferences
    extends BaseReferences<_$AppDatabase, $GamesTable, GameRow> {
  $$GamesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TrophyGroupsTable, List<TrophyGroupRow>>
  _trophyGroupsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trophyGroups,
    aliasName: 'games__slug__trophy_groups__game_slug',
  );

  $$TrophyGroupsTableProcessedTableManager get trophyGroupsRefs {
    final manager = $$TrophyGroupsTableTableManager(
      $_db,
      $_db.trophyGroups,
    ).filter((f) => f.gameSlug.slug.sqlEquals($_itemColumn<String>('slug')!));

    final cache = $_typedResult.readTableOrNull(_trophyGroupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrophiesTable, List<TrophyRow>>
  _trophiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trophies,
    aliasName: 'games__slug__trophies__game_slug',
  );

  $$TrophiesTableProcessedTableManager get trophiesRefs {
    final manager = $$TrophiesTableTableManager(
      $_db,
      $_db.trophies,
    ).filter((f) => f.gameSlug.slug.sqlEquals($_itemColumn<String>('slug')!));

    final cache = $_typedResult.readTableOrNull(_trophiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GamesTableFilterComposer extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> trophyGroupsRefs(
    Expression<bool> Function($$TrophyGroupsTableFilterComposer f) f,
  ) {
    final $$TrophyGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slug,
      referencedTable: $db.trophyGroups,
      getReferencedColumn: (t) => t.gameSlug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrophyGroupsTableFilterComposer(
            $db: $db,
            $table: $db.trophyGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trophiesRefs(
    Expression<bool> Function($$TrophiesTableFilterComposer f) f,
  ) {
    final $$TrophiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slug,
      referencedTable: $db.trophies,
      getReferencedColumn: (t) => t.gameSlug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrophiesTableFilterComposer(
            $db: $db,
            $table: $db.trophies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableOrderingComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  Expression<T> trophyGroupsRefs<T extends Object>(
    Expression<T> Function($$TrophyGroupsTableAnnotationComposer a) f,
  ) {
    final $$TrophyGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slug,
      referencedTable: $db.trophyGroups,
      getReferencedColumn: (t) => t.gameSlug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrophyGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.trophyGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trophiesRefs<T extends Object>(
    Expression<T> Function($$TrophiesTableAnnotationComposer a) f,
  ) {
    final $$TrophiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slug,
      referencedTable: $db.trophies,
      getReferencedColumn: (t) => t.gameSlug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrophiesTableAnnotationComposer(
            $db: $db,
            $table: $db.trophies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GamesTable,
          GameRow,
          $$GamesTableFilterComposer,
          $$GamesTableOrderingComposer,
          $$GamesTableAnnotationComposer,
          $$GamesTableCreateCompanionBuilder,
          $$GamesTableUpdateCompanionBuilder,
          (GameRow, $$GamesTableReferences),
          GameRow,
          PrefetchHooks Function({bool trophyGroupsRefs, bool trophiesRefs})
        > {
  $$GamesTableTableManager(_$AppDatabase db, $GamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> slug = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion(
                slug: slug,
                title: title,
                platform: platform,
                image: image,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String slug,
                required String title,
                required String platform,
                Value<String?> image = const Value.absent(),
                required DateTime addedAt,
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion.insert(
                slug: slug,
                title: title,
                platform: platform,
                image: image,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GamesTable, GameRow>(table),
                  $$GamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({trophyGroupsRefs = false, trophiesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (trophyGroupsRefs) db.trophyGroups,
                    if (trophiesRefs) db.trophies,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (trophyGroupsRefs)
                        await $_getPrefetchedDataByColumns<
                          GameRow,
                          $GamesTable,
                          TrophyGroupRow,
                          $TrophyGroupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GamesTableReferences
                              ._trophyGroupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GamesTableReferences(
                                db,
                                table,
                                p0,
                              ).trophyGroupsRefs,
                          currentColumn: 'slug',
                          referencedColumn: 'game_slug',
                          typedResults: items,
                        ),
                      if (trophiesRefs)
                        await $_getPrefetchedDataByColumns<
                          GameRow,
                          $GamesTable,
                          TrophyRow,
                          $TrophiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$GamesTableReferences
                              ._trophiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GamesTableReferences(
                                db,
                                table,
                                p0,
                              ).trophiesRefs,
                          currentColumn: 'slug',
                          referencedColumn: 'game_slug',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GamesTable,
      GameRow,
      $$GamesTableFilterComposer,
      $$GamesTableOrderingComposer,
      $$GamesTableAnnotationComposer,
      $$GamesTableCreateCompanionBuilder,
      $$GamesTableUpdateCompanionBuilder,
      (GameRow, $$GamesTableReferences),
      GameRow,
      PrefetchHooks Function({bool trophyGroupsRefs, bool trophiesRefs})
    >;
typedef $$TrophyGroupsTableCreateCompanionBuilder =
    TrophyGroupsCompanion Function({
      required String gameSlug,
      required String groupId,
      required String name,
      required bool isDlc,
      required int position,
      Value<int> rowid,
    });
typedef $$TrophyGroupsTableUpdateCompanionBuilder =
    TrophyGroupsCompanion Function({
      Value<String> gameSlug,
      Value<String> groupId,
      Value<String> name,
      Value<bool> isDlc,
      Value<int> position,
      Value<int> rowid,
    });

final class $$TrophyGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $TrophyGroupsTable, TrophyGroupRow> {
  $$TrophyGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GamesTable _gameSlugTable(_$AppDatabase db) =>
      db.games.createAlias('trophy_groups__game_slug__games__slug');

  $$GamesTableProcessedTableManager get gameSlug {
    final $_column = $_itemColumn<String>('game_slug')!;

    final manager = $$GamesTableTableManager(
      $_db,
      $_db.games,
    ).filter((f) => f.slug.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameSlugTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrophyGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $TrophyGroupsTable> {
  $$TrophyGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDlc => $composableBuilder(
    column: $table.isDlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$GamesTableFilterComposer get gameSlug {
    final $$GamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameSlug,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.slug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableFilterComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrophyGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrophyGroupsTable> {
  $$TrophyGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDlc => $composableBuilder(
    column: $table.isDlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$GamesTableOrderingComposer get gameSlug {
    final $$GamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameSlug,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.slug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableOrderingComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrophyGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrophyGroupsTable> {
  $$TrophyGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isDlc =>
      $composableBuilder(column: $table.isDlc, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$GamesTableAnnotationComposer get gameSlug {
    final $$GamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameSlug,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.slug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableAnnotationComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrophyGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrophyGroupsTable,
          TrophyGroupRow,
          $$TrophyGroupsTableFilterComposer,
          $$TrophyGroupsTableOrderingComposer,
          $$TrophyGroupsTableAnnotationComposer,
          $$TrophyGroupsTableCreateCompanionBuilder,
          $$TrophyGroupsTableUpdateCompanionBuilder,
          (TrophyGroupRow, $$TrophyGroupsTableReferences),
          TrophyGroupRow,
          PrefetchHooks Function({bool gameSlug})
        > {
  $$TrophyGroupsTableTableManager(_$AppDatabase db, $TrophyGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrophyGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrophyGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrophyGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gameSlug = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isDlc = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrophyGroupsCompanion(
                gameSlug: gameSlug,
                groupId: groupId,
                name: name,
                isDlc: isDlc,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gameSlug,
                required String groupId,
                required String name,
                required bool isDlc,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => TrophyGroupsCompanion.insert(
                gameSlug: gameSlug,
                groupId: groupId,
                name: name,
                isDlc: isDlc,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrophyGroupsTable, TrophyGroupRow>(table),
                  $$TrophyGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gameSlug = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (gameSlug) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gameSlug,
                        referencedTable: $$TrophyGroupsTableReferences
                            ._gameSlugTable(db),
                        referencedColumn: $$TrophyGroupsTableReferences
                            ._gameSlugTable(db)
                            .slug,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrophyGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrophyGroupsTable,
      TrophyGroupRow,
      $$TrophyGroupsTableFilterComposer,
      $$TrophyGroupsTableOrderingComposer,
      $$TrophyGroupsTableAnnotationComposer,
      $$TrophyGroupsTableCreateCompanionBuilder,
      $$TrophyGroupsTableUpdateCompanionBuilder,
      (TrophyGroupRow, $$TrophyGroupsTableReferences),
      TrophyGroupRow,
      PrefetchHooks Function({bool gameSlug})
    >;
typedef $$TrophiesTableCreateCompanionBuilder = TrophiesCompanion Function({
  required String gameSlug,
  required String id,
  required String groupId,
  required String name,
  Value<String?> nameEn,
  required String description,
  required String type,
  Value<String?> icon,
  required bool hidden,
  Value<double?> rarity,
  required int position,
  Value<DateTime?> earnedAt,
  Value<int> rowid,
});
typedef $$TrophiesTableUpdateCompanionBuilder = TrophiesCompanion Function({
  Value<String> gameSlug,
  Value<String> id,
  Value<String> groupId,
  Value<String> name,
  Value<String?> nameEn,
  Value<String> description,
  Value<String> type,
  Value<String?> icon,
  Value<bool> hidden,
  Value<double?> rarity,
  Value<int> position,
  Value<DateTime?> earnedAt,
  Value<int> rowid,
});

final class $$TrophiesTableReferences
    extends BaseReferences<_$AppDatabase, $TrophiesTable, TrophyRow> {
  $$TrophiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GamesTable _gameSlugTable(_$AppDatabase db) =>
      db.games.createAlias('trophies__game_slug__games__slug');

  $$GamesTableProcessedTableManager get gameSlug {
    final $_column = $_itemColumn<String>('game_slug')!;

    final manager = $$GamesTableTableManager(
      $_db,
      $_db.games,
    ).filter((f) => f.slug.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameSlugTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrophiesTableFilterComposer
    extends Composer<_$AppDatabase, $TrophiesTable> {
  $$TrophiesTableFilterComposer({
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

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get earnedAt => $composableBuilder(
    column: $table.earnedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GamesTableFilterComposer get gameSlug {
    final $$GamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameSlug,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.slug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableFilterComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrophiesTableOrderingComposer
    extends Composer<_$AppDatabase, $TrophiesTable> {
  $$TrophiesTableOrderingComposer({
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

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get earnedAt => $composableBuilder(
    column: $table.earnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GamesTableOrderingComposer get gameSlug {
    final $$GamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameSlug,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.slug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableOrderingComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrophiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrophiesTable> {
  $$TrophiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<double> get rarity =>
      $composableBuilder(column: $table.rarity, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get earnedAt =>
      $composableBuilder(column: $table.earnedAt, builder: (column) => column);

  $$GamesTableAnnotationComposer get gameSlug {
    final $$GamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameSlug,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.slug,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableAnnotationComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrophiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrophiesTable,
          TrophyRow,
          $$TrophiesTableFilterComposer,
          $$TrophiesTableOrderingComposer,
          $$TrophiesTableAnnotationComposer,
          $$TrophiesTableCreateCompanionBuilder,
          $$TrophiesTableUpdateCompanionBuilder,
          (TrophyRow, $$TrophiesTableReferences),
          TrophyRow,
          PrefetchHooks Function({bool gameSlug})
        > {
  $$TrophiesTableTableManager(_$AppDatabase db, $TrophiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrophiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrophiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrophiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gameSlug = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<double?> rarity = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime?> earnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrophiesCompanion(
                gameSlug: gameSlug,
                id: id,
                groupId: groupId,
                name: name,
                nameEn: nameEn,
                description: description,
                type: type,
                icon: icon,
                hidden: hidden,
                rarity: rarity,
                position: position,
                earnedAt: earnedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gameSlug,
                required String id,
                required String groupId,
                required String name,
                Value<String?> nameEn = const Value.absent(),
                required String description,
                required String type,
                Value<String?> icon = const Value.absent(),
                required bool hidden,
                Value<double?> rarity = const Value.absent(),
                required int position,
                Value<DateTime?> earnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrophiesCompanion.insert(
                gameSlug: gameSlug,
                id: id,
                groupId: groupId,
                name: name,
                nameEn: nameEn,
                description: description,
                type: type,
                icon: icon,
                hidden: hidden,
                rarity: rarity,
                position: position,
                earnedAt: earnedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrophiesTable, TrophyRow>(table),
                  $$TrophiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gameSlug = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (gameSlug) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gameSlug,
                        referencedTable: $$TrophiesTableReferences
                            ._gameSlugTable(db),
                        referencedColumn: $$TrophiesTableReferences
                            ._gameSlugTable(db)
                            .slug,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrophiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrophiesTable,
      TrophyRow,
      $$TrophiesTableFilterComposer,
      $$TrophiesTableOrderingComposer,
      $$TrophiesTableAnnotationComposer,
      $$TrophiesTableCreateCompanionBuilder,
      $$TrophiesTableUpdateCompanionBuilder,
      (TrophyRow, $$TrophiesTableReferences),
      TrophyRow,
      PrefetchHooks Function({bool gameSlug})
    >;
typedef $$GuideCacheTableCreateCompanionBuilder = GuideCacheCompanion Function({
  required String gameSlug,
  required String payload,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$GuideCacheTableUpdateCompanionBuilder = GuideCacheCompanion Function({
  Value<String> gameSlug,
  Value<String> payload,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$GuideCacheTableFilterComposer
    extends Composer<_$AppDatabase, $GuideCacheTable> {
  $$GuideCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gameSlug => $composableBuilder(
    column: $table.gameSlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GuideCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $GuideCacheTable> {
  $$GuideCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gameSlug => $composableBuilder(
    column: $table.gameSlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GuideCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $GuideCacheTable> {
  $$GuideCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gameSlug =>
      $composableBuilder(column: $table.gameSlug, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$GuideCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GuideCacheTable,
          GuideCacheRow,
          $$GuideCacheTableFilterComposer,
          $$GuideCacheTableOrderingComposer,
          $$GuideCacheTableAnnotationComposer,
          $$GuideCacheTableCreateCompanionBuilder,
          $$GuideCacheTableUpdateCompanionBuilder,
          (
            GuideCacheRow,
            BaseReferences<_$AppDatabase, $GuideCacheTable, GuideCacheRow>,
          ),
          GuideCacheRow,
          PrefetchHooks Function()
        > {
  $$GuideCacheTableTableManager(_$AppDatabase db, $GuideCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuideCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuideCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuideCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gameSlug = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideCacheCompanion(
                gameSlug: gameSlug,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gameSlug,
                required String payload,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => GuideCacheCompanion.insert(
                gameSlug: gameSlug,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuideCacheTable, GuideCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GuideCacheTable,
                    GuideCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuideCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GuideCacheTable,
      GuideCacheRow,
      $$GuideCacheTableFilterComposer,
      $$GuideCacheTableOrderingComposer,
      $$GuideCacheTableAnnotationComposer,
      $$GuideCacheTableCreateCompanionBuilder,
      $$GuideCacheTableUpdateCompanionBuilder,
      (
        GuideCacheRow,
        BaseReferences<_$AppDatabase, $GuideCacheTable, GuideCacheRow>,
      ),
      GuideCacheRow,
      PrefetchHooks Function()
    >;
typedef $$TranslationsTableCreateCompanionBuilder =
    TranslationsCompanion Function({
      required String cacheKey,
      required String translatedText,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$TranslationsTableUpdateCompanionBuilder =
    TranslationsCompanion Function({
      Value<String> cacheKey,
      Value<String> translatedText,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$TranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $TranslationsTable> {
  $$TranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translatedText => $composableBuilder(
    column: $table.translatedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $TranslationsTable> {
  $$TranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translatedText => $composableBuilder(
    column: $table.translatedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TranslationsTable> {
  $$TranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get translatedText => $composableBuilder(
    column: $table.translatedText,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$TranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TranslationsTable,
          TranslationRow,
          $$TranslationsTableFilterComposer,
          $$TranslationsTableOrderingComposer,
          $$TranslationsTableAnnotationComposer,
          $$TranslationsTableCreateCompanionBuilder,
          $$TranslationsTableUpdateCompanionBuilder,
          (
            TranslationRow,
            BaseReferences<_$AppDatabase, $TranslationsTable, TranslationRow>,
          ),
          TranslationRow,
          PrefetchHooks Function()
        > {
  $$TranslationsTableTableManager(_$AppDatabase db, $TranslationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranslationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> translatedText = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranslationsCompanion(
                cacheKey: cacheKey,
                translatedText: translatedText,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String translatedText,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => TranslationsCompanion.insert(
                cacheKey: cacheKey,
                translatedText: translatedText,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TranslationsTable, TranslationRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TranslationsTable,
                    TranslationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TranslationsTable,
      TranslationRow,
      $$TranslationsTableFilterComposer,
      $$TranslationsTableOrderingComposer,
      $$TranslationsTableAnnotationComposer,
      $$TranslationsTableCreateCompanionBuilder,
      $$TranslationsTableUpdateCompanionBuilder,
      (
        TranslationRow,
        BaseReferences<_$AppDatabase, $TranslationsTable, TranslationRow>,
      ),
      TranslationRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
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

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GamesTableTableManager get games =>
      $$GamesTableTableManager(_db, _db.games);
  $$TrophyGroupsTableTableManager get trophyGroups =>
      $$TrophyGroupsTableTableManager(_db, _db.trophyGroups);
  $$TrophiesTableTableManager get trophies =>
      $$TrophiesTableTableManager(_db, _db.trophies);
  $$GuideCacheTableTableManager get guideCache =>
      $$GuideCacheTableTableManager(_db, _db.guideCache);
  $$TranslationsTableTableManager get translations =>
      $$TranslationsTableTableManager(_db, _db.translations);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
