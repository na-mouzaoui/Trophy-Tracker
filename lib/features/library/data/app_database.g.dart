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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GamesTable games = $GamesTable(this);
  late final $TrophyGroupsTable trophyGroups = $TrophyGroupsTable(this);
  late final $TrophiesTable trophies = $TrophiesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    games,
    trophyGroups,
    trophies,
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GamesTableTableManager get games =>
      $$GamesTableTableManager(_db, _db.games);
  $$TrophyGroupsTableTableManager get trophyGroups =>
      $$TrophyGroupsTableTableManager(_db, _db.trophyGroups);
  $$TrophiesTableTableManager get trophies =>
      $$TrophiesTableTableManager(_db, _db.trophies);
}
