// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'databaze.dart';

// ignore_for_file: type=lint
class $HonitbyTable extends Honitby with TableInfo<$HonitbyTable, Honitba> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HonitbyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _vytvorenoMeta = const VerificationMeta(
    'vytvoreno',
  );
  @override
  late final GeneratedColumn<DateTime> vytvoreno = GeneratedColumn<DateTime>(
    'vytvoreno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _zmenenoMeta = const VerificationMeta(
    'zmeneno',
  );
  @override
  late final GeneratedColumn<DateTime> zmeneno = GeneratedColumn<DateTime>(
    'zmeneno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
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
  static const VerificationMeta _nazevMeta = const VerificationMeta('nazev');
  @override
  late final GeneratedColumn<String> nazev = GeneratedColumn<String>(
    'nazev',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kodMeta = const VerificationMeta('kod');
  @override
  late final GeneratedColumn<String> kod = GeneratedColumn<String>(
    'kod',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TypHonitby, String> typ =
      GeneratedColumn<String>(
        'typ',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TypHonitby.honitba.name),
      ).withConverter<TypHonitby>($HonitbyTable.$convertertyp);
  static const VerificationMeta _hraniceGeojsonMeta = const VerificationMeta(
    'hraniceGeojson',
  );
  @override
  late final GeneratedColumn<String> hraniceGeojson = GeneratedColumn<String>(
    'hranice_geojson',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vymeraHaMeta = const VerificationMeta(
    'vymeraHa',
  );
  @override
  late final GeneratedColumn<double> vymeraHa = GeneratedColumn<double>(
    'vymera_ha',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _poznamkaMeta = const VerificationMeta(
    'poznamka',
  );
  @override
  late final GeneratedColumn<String> poznamka = GeneratedColumn<String>(
    'poznamka',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    nazev,
    kod,
    typ,
    hraniceGeojson,
    vymeraHa,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'honitby';
  @override
  VerificationContext validateIntegrity(
    Insertable<Honitba> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vytvoreno')) {
      context.handle(
        _vytvorenoMeta,
        vytvoreno.isAcceptableOrUnknown(data['vytvoreno']!, _vytvorenoMeta),
      );
    }
    if (data.containsKey('zmeneno')) {
      context.handle(
        _zmenenoMeta,
        zmeneno.isAcceptableOrUnknown(data['zmeneno']!, _zmenenoMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nazev')) {
      context.handle(
        _nazevMeta,
        nazev.isAcceptableOrUnknown(data['nazev']!, _nazevMeta),
      );
    } else if (isInserting) {
      context.missing(_nazevMeta);
    }
    if (data.containsKey('kod')) {
      context.handle(
        _kodMeta,
        kod.isAcceptableOrUnknown(data['kod']!, _kodMeta),
      );
    }
    if (data.containsKey('hranice_geojson')) {
      context.handle(
        _hraniceGeojsonMeta,
        hraniceGeojson.isAcceptableOrUnknown(
          data['hranice_geojson']!,
          _hraniceGeojsonMeta,
        ),
      );
    }
    if (data.containsKey('vymera_ha')) {
      context.handle(
        _vymeraHaMeta,
        vymeraHa.isAcceptableOrUnknown(data['vymera_ha']!, _vymeraHaMeta),
      );
    }
    if (data.containsKey('poznamka')) {
      context.handle(
        _poznamkaMeta,
        poznamka.isAcceptableOrUnknown(data['poznamka']!, _poznamkaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Honitba map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Honitba(
      vytvoreno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vytvoreno'],
      )!,
      zmeneno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}zmeneno'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nazev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nazev'],
      )!,
      kod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kod'],
      ),
      typ: $HonitbyTable.$convertertyp.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}typ'],
        )!,
      ),
      hraniceGeojson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hranice_geojson'],
      ),
      vymeraHa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vymera_ha'],
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $HonitbyTable createAlias(String alias) {
    return $HonitbyTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TypHonitby, String, String> $convertertyp =
      const EnumNameConverter<TypHonitby>(TypHonitby.values);
}

class Honitba extends DataClass implements Insertable<Honitba> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final String nazev;

  /// Kód honitby podle NLI (Národní lesnický institut).
  final String? kod;
  final TypHonitby typ;

  /// Hranice jako GeoJSON (Polygon, WGS 84).
  final String? hraniceGeojson;

  /// Výměra v hektarech podle NLI (od verze schématu 2).
  final double? vymeraHa;
  final String? poznamka;
  const Honitba({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.nazev,
    this.kod,
    required this.typ,
    this.hraniceGeojson,
    this.vymeraHa,
    this.poznamka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    map['nazev'] = Variable<String>(nazev);
    if (!nullToAbsent || kod != null) {
      map['kod'] = Variable<String>(kod);
    }
    {
      map['typ'] = Variable<String>($HonitbyTable.$convertertyp.toSql(typ));
    }
    if (!nullToAbsent || hraniceGeojson != null) {
      map['hranice_geojson'] = Variable<String>(hraniceGeojson);
    }
    if (!nullToAbsent || vymeraHa != null) {
      map['vymera_ha'] = Variable<double>(vymeraHa);
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  HonitbyCompanion toCompanion(bool nullToAbsent) {
    return HonitbyCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      nazev: Value(nazev),
      kod: kod == null && nullToAbsent ? const Value.absent() : Value(kod),
      typ: Value(typ),
      hraniceGeojson: hraniceGeojson == null && nullToAbsent
          ? const Value.absent()
          : Value(hraniceGeojson),
      vymeraHa: vymeraHa == null && nullToAbsent
          ? const Value.absent()
          : Value(vymeraHa),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Honitba.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Honitba(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      nazev: serializer.fromJson<String>(json['nazev']),
      kod: serializer.fromJson<String?>(json['kod']),
      typ: $HonitbyTable.$convertertyp.fromJson(
        serializer.fromJson<String>(json['typ']),
      ),
      hraniceGeojson: serializer.fromJson<String?>(json['hraniceGeojson']),
      vymeraHa: serializer.fromJson<double?>(json['vymeraHa']),
      poznamka: serializer.fromJson<String?>(json['poznamka']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vytvoreno': serializer.toJson<DateTime>(vytvoreno),
      'zmeneno': serializer.toJson<DateTime>(zmeneno),
      'id': serializer.toJson<int>(id),
      'nazev': serializer.toJson<String>(nazev),
      'kod': serializer.toJson<String?>(kod),
      'typ': serializer.toJson<String>($HonitbyTable.$convertertyp.toJson(typ)),
      'hraniceGeojson': serializer.toJson<String?>(hraniceGeojson),
      'vymeraHa': serializer.toJson<double?>(vymeraHa),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Honitba copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    String? nazev,
    Value<String?> kod = const Value.absent(),
    TypHonitby? typ,
    Value<String?> hraniceGeojson = const Value.absent(),
    Value<double?> vymeraHa = const Value.absent(),
    Value<String?> poznamka = const Value.absent(),
  }) => Honitba(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    nazev: nazev ?? this.nazev,
    kod: kod.present ? kod.value : this.kod,
    typ: typ ?? this.typ,
    hraniceGeojson: hraniceGeojson.present
        ? hraniceGeojson.value
        : this.hraniceGeojson,
    vymeraHa: vymeraHa.present ? vymeraHa.value : this.vymeraHa,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Honitba copyWithCompanion(HonitbyCompanion data) {
    return Honitba(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      nazev: data.nazev.present ? data.nazev.value : this.nazev,
      kod: data.kod.present ? data.kod.value : this.kod,
      typ: data.typ.present ? data.typ.value : this.typ,
      hraniceGeojson: data.hraniceGeojson.present
          ? data.hraniceGeojson.value
          : this.hraniceGeojson,
      vymeraHa: data.vymeraHa.present ? data.vymeraHa.value : this.vymeraHa,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Honitba(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('nazev: $nazev, ')
          ..write('kod: $kod, ')
          ..write('typ: $typ, ')
          ..write('hraniceGeojson: $hraniceGeojson, ')
          ..write('vymeraHa: $vymeraHa, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    nazev,
    kod,
    typ,
    hraniceGeojson,
    vymeraHa,
    poznamka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Honitba &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.nazev == this.nazev &&
          other.kod == this.kod &&
          other.typ == this.typ &&
          other.hraniceGeojson == this.hraniceGeojson &&
          other.vymeraHa == this.vymeraHa &&
          other.poznamka == this.poznamka);
}

class HonitbyCompanion extends UpdateCompanion<Honitba> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<String> nazev;
  final Value<String?> kod;
  final Value<TypHonitby> typ;
  final Value<String?> hraniceGeojson;
  final Value<double?> vymeraHa;
  final Value<String?> poznamka;
  const HonitbyCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.nazev = const Value.absent(),
    this.kod = const Value.absent(),
    this.typ = const Value.absent(),
    this.hraniceGeojson = const Value.absent(),
    this.vymeraHa = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  HonitbyCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required String nazev,
    this.kod = const Value.absent(),
    this.typ = const Value.absent(),
    this.hraniceGeojson = const Value.absent(),
    this.vymeraHa = const Value.absent(),
    this.poznamka = const Value.absent(),
  }) : nazev = Value(nazev);
  static Insertable<Honitba> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<String>? nazev,
    Expression<String>? kod,
    Expression<String>? typ,
    Expression<String>? hraniceGeojson,
    Expression<double>? vymeraHa,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (nazev != null) 'nazev': nazev,
      if (kod != null) 'kod': kod,
      if (typ != null) 'typ': typ,
      if (hraniceGeojson != null) 'hranice_geojson': hraniceGeojson,
      if (vymeraHa != null) 'vymera_ha': vymeraHa,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  HonitbyCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<String>? nazev,
    Value<String?>? kod,
    Value<TypHonitby>? typ,
    Value<String?>? hraniceGeojson,
    Value<double?>? vymeraHa,
    Value<String?>? poznamka,
  }) {
    return HonitbyCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      nazev: nazev ?? this.nazev,
      kod: kod ?? this.kod,
      typ: typ ?? this.typ,
      hraniceGeojson: hraniceGeojson ?? this.hraniceGeojson,
      vymeraHa: vymeraHa ?? this.vymeraHa,
      poznamka: poznamka ?? this.poznamka,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vytvoreno.present) {
      map['vytvoreno'] = Variable<DateTime>(vytvoreno.value);
    }
    if (zmeneno.present) {
      map['zmeneno'] = Variable<DateTime>(zmeneno.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nazev.present) {
      map['nazev'] = Variable<String>(nazev.value);
    }
    if (kod.present) {
      map['kod'] = Variable<String>(kod.value);
    }
    if (typ.present) {
      map['typ'] = Variable<String>(
        $HonitbyTable.$convertertyp.toSql(typ.value),
      );
    }
    if (hraniceGeojson.present) {
      map['hranice_geojson'] = Variable<String>(hraniceGeojson.value);
    }
    if (vymeraHa.present) {
      map['vymera_ha'] = Variable<double>(vymeraHa.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HonitbyCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('nazev: $nazev, ')
          ..write('kod: $kod, ')
          ..write('typ: $typ, ')
          ..write('hraniceGeojson: $hraniceGeojson, ')
          ..write('vymeraHa: $vymeraHa, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }
}

class $ZonyTable extends Zony with TableInfo<$ZonyTable, Zona> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ZonyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _vytvorenoMeta = const VerificationMeta(
    'vytvoreno',
  );
  @override
  late final GeneratedColumn<DateTime> vytvoreno = GeneratedColumn<DateTime>(
    'vytvoreno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _zmenenoMeta = const VerificationMeta(
    'zmeneno',
  );
  @override
  late final GeneratedColumn<DateTime> zmeneno = GeneratedColumn<DateTime>(
    'zmeneno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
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
  static const VerificationMeta _honitbaIdMeta = const VerificationMeta(
    'honitbaId',
  );
  @override
  late final GeneratedColumn<int> honitbaId = GeneratedColumn<int>(
    'honitba_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES honitby (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nazevMeta = const VerificationMeta('nazev');
  @override
  late final GeneratedColumn<String> nazev = GeneratedColumn<String>(
    'nazev',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TypZony, String> typ =
      GeneratedColumn<String>(
        'typ',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TypZony>($ZonyTable.$convertertyp);
  static const VerificationMeta _polygonGeojsonMeta = const VerificationMeta(
    'polygonGeojson',
  );
  @override
  late final GeneratedColumn<String> polygonGeojson = GeneratedColumn<String>(
    'polygon_geojson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barvaMeta = const VerificationMeta('barva');
  @override
  late final GeneratedColumn<int> barva = GeneratedColumn<int>(
    'barva',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _poznamkaMeta = const VerificationMeta(
    'poznamka',
  );
  @override
  late final GeneratedColumn<String> poznamka = GeneratedColumn<String>(
    'poznamka',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    honitbaId,
    nazev,
    typ,
    polygonGeojson,
    barva,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'zony';
  @override
  VerificationContext validateIntegrity(
    Insertable<Zona> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vytvoreno')) {
      context.handle(
        _vytvorenoMeta,
        vytvoreno.isAcceptableOrUnknown(data['vytvoreno']!, _vytvorenoMeta),
      );
    }
    if (data.containsKey('zmeneno')) {
      context.handle(
        _zmenenoMeta,
        zmeneno.isAcceptableOrUnknown(data['zmeneno']!, _zmenenoMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('honitba_id')) {
      context.handle(
        _honitbaIdMeta,
        honitbaId.isAcceptableOrUnknown(data['honitba_id']!, _honitbaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_honitbaIdMeta);
    }
    if (data.containsKey('nazev')) {
      context.handle(
        _nazevMeta,
        nazev.isAcceptableOrUnknown(data['nazev']!, _nazevMeta),
      );
    } else if (isInserting) {
      context.missing(_nazevMeta);
    }
    if (data.containsKey('polygon_geojson')) {
      context.handle(
        _polygonGeojsonMeta,
        polygonGeojson.isAcceptableOrUnknown(
          data['polygon_geojson']!,
          _polygonGeojsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_polygonGeojsonMeta);
    }
    if (data.containsKey('barva')) {
      context.handle(
        _barvaMeta,
        barva.isAcceptableOrUnknown(data['barva']!, _barvaMeta),
      );
    }
    if (data.containsKey('poznamka')) {
      context.handle(
        _poznamkaMeta,
        poznamka.isAcceptableOrUnknown(data['poznamka']!, _poznamkaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Zona map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Zona(
      vytvoreno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vytvoreno'],
      )!,
      zmeneno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}zmeneno'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      honitbaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}honitba_id'],
      )!,
      nazev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nazev'],
      )!,
      typ: $ZonyTable.$convertertyp.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}typ'],
        )!,
      ),
      polygonGeojson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}polygon_geojson'],
      )!,
      barva: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}barva'],
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $ZonyTable createAlias(String alias) {
    return $ZonyTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TypZony, String, String> $convertertyp =
      const EnumNameConverter<TypZony>(TypZony.values);
}

class Zona extends DataClass implements Insertable<Zona> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final int honitbaId;
  final String nazev;
  final TypZony typ;
  final String polygonGeojson;

  /// Barva jako ARGB číslo.
  final int? barva;
  final String? poznamka;
  const Zona({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.honitbaId,
    required this.nazev,
    required this.typ,
    required this.polygonGeojson,
    this.barva,
    this.poznamka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    map['honitba_id'] = Variable<int>(honitbaId);
    map['nazev'] = Variable<String>(nazev);
    {
      map['typ'] = Variable<String>($ZonyTable.$convertertyp.toSql(typ));
    }
    map['polygon_geojson'] = Variable<String>(polygonGeojson);
    if (!nullToAbsent || barva != null) {
      map['barva'] = Variable<int>(barva);
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  ZonyCompanion toCompanion(bool nullToAbsent) {
    return ZonyCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      honitbaId: Value(honitbaId),
      nazev: Value(nazev),
      typ: Value(typ),
      polygonGeojson: Value(polygonGeojson),
      barva: barva == null && nullToAbsent
          ? const Value.absent()
          : Value(barva),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Zona.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Zona(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      honitbaId: serializer.fromJson<int>(json['honitbaId']),
      nazev: serializer.fromJson<String>(json['nazev']),
      typ: $ZonyTable.$convertertyp.fromJson(
        serializer.fromJson<String>(json['typ']),
      ),
      polygonGeojson: serializer.fromJson<String>(json['polygonGeojson']),
      barva: serializer.fromJson<int?>(json['barva']),
      poznamka: serializer.fromJson<String?>(json['poznamka']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vytvoreno': serializer.toJson<DateTime>(vytvoreno),
      'zmeneno': serializer.toJson<DateTime>(zmeneno),
      'id': serializer.toJson<int>(id),
      'honitbaId': serializer.toJson<int>(honitbaId),
      'nazev': serializer.toJson<String>(nazev),
      'typ': serializer.toJson<String>($ZonyTable.$convertertyp.toJson(typ)),
      'polygonGeojson': serializer.toJson<String>(polygonGeojson),
      'barva': serializer.toJson<int?>(barva),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Zona copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    int? honitbaId,
    String? nazev,
    TypZony? typ,
    String? polygonGeojson,
    Value<int?> barva = const Value.absent(),
    Value<String?> poznamka = const Value.absent(),
  }) => Zona(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    honitbaId: honitbaId ?? this.honitbaId,
    nazev: nazev ?? this.nazev,
    typ: typ ?? this.typ,
    polygonGeojson: polygonGeojson ?? this.polygonGeojson,
    barva: barva.present ? barva.value : this.barva,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Zona copyWithCompanion(ZonyCompanion data) {
    return Zona(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      honitbaId: data.honitbaId.present ? data.honitbaId.value : this.honitbaId,
      nazev: data.nazev.present ? data.nazev.value : this.nazev,
      typ: data.typ.present ? data.typ.value : this.typ,
      polygonGeojson: data.polygonGeojson.present
          ? data.polygonGeojson.value
          : this.polygonGeojson,
      barva: data.barva.present ? data.barva.value : this.barva,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Zona(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaId: $honitbaId, ')
          ..write('nazev: $nazev, ')
          ..write('typ: $typ, ')
          ..write('polygonGeojson: $polygonGeojson, ')
          ..write('barva: $barva, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    honitbaId,
    nazev,
    typ,
    polygonGeojson,
    barva,
    poznamka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Zona &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.honitbaId == this.honitbaId &&
          other.nazev == this.nazev &&
          other.typ == this.typ &&
          other.polygonGeojson == this.polygonGeojson &&
          other.barva == this.barva &&
          other.poznamka == this.poznamka);
}

class ZonyCompanion extends UpdateCompanion<Zona> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<int> honitbaId;
  final Value<String> nazev;
  final Value<TypZony> typ;
  final Value<String> polygonGeojson;
  final Value<int?> barva;
  final Value<String?> poznamka;
  const ZonyCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.honitbaId = const Value.absent(),
    this.nazev = const Value.absent(),
    this.typ = const Value.absent(),
    this.polygonGeojson = const Value.absent(),
    this.barva = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  ZonyCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required int honitbaId,
    required String nazev,
    required TypZony typ,
    required String polygonGeojson,
    this.barva = const Value.absent(),
    this.poznamka = const Value.absent(),
  }) : honitbaId = Value(honitbaId),
       nazev = Value(nazev),
       typ = Value(typ),
       polygonGeojson = Value(polygonGeojson);
  static Insertable<Zona> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<int>? honitbaId,
    Expression<String>? nazev,
    Expression<String>? typ,
    Expression<String>? polygonGeojson,
    Expression<int>? barva,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (honitbaId != null) 'honitba_id': honitbaId,
      if (nazev != null) 'nazev': nazev,
      if (typ != null) 'typ': typ,
      if (polygonGeojson != null) 'polygon_geojson': polygonGeojson,
      if (barva != null) 'barva': barva,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  ZonyCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<int>? honitbaId,
    Value<String>? nazev,
    Value<TypZony>? typ,
    Value<String>? polygonGeojson,
    Value<int?>? barva,
    Value<String?>? poznamka,
  }) {
    return ZonyCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      honitbaId: honitbaId ?? this.honitbaId,
      nazev: nazev ?? this.nazev,
      typ: typ ?? this.typ,
      polygonGeojson: polygonGeojson ?? this.polygonGeojson,
      barva: barva ?? this.barva,
      poznamka: poznamka ?? this.poznamka,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vytvoreno.present) {
      map['vytvoreno'] = Variable<DateTime>(vytvoreno.value);
    }
    if (zmeneno.present) {
      map['zmeneno'] = Variable<DateTime>(zmeneno.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (honitbaId.present) {
      map['honitba_id'] = Variable<int>(honitbaId.value);
    }
    if (nazev.present) {
      map['nazev'] = Variable<String>(nazev.value);
    }
    if (typ.present) {
      map['typ'] = Variable<String>($ZonyTable.$convertertyp.toSql(typ.value));
    }
    if (polygonGeojson.present) {
      map['polygon_geojson'] = Variable<String>(polygonGeojson.value);
    }
    if (barva.present) {
      map['barva'] = Variable<int>(barva.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ZonyCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaId: $honitbaId, ')
          ..write('nazev: $nazev, ')
          ..write('typ: $typ, ')
          ..write('polygonGeojson: $polygonGeojson, ')
          ..write('barva: $barva, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }
}

class $ZarizeniTabulkaTable extends ZarizeniTabulka
    with TableInfo<$ZarizeniTabulkaTable, Zarizeni> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ZarizeniTabulkaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _vytvorenoMeta = const VerificationMeta(
    'vytvoreno',
  );
  @override
  late final GeneratedColumn<DateTime> vytvoreno = GeneratedColumn<DateTime>(
    'vytvoreno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _zmenenoMeta = const VerificationMeta(
    'zmeneno',
  );
  @override
  late final GeneratedColumn<DateTime> zmeneno = GeneratedColumn<DateTime>(
    'zmeneno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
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
  static const VerificationMeta _honitbaIdMeta = const VerificationMeta(
    'honitbaId',
  );
  @override
  late final GeneratedColumn<int> honitbaId = GeneratedColumn<int>(
    'honitba_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES honitby (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TypZarizeni, String> typ =
      GeneratedColumn<String>(
        'typ',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TypZarizeni>($ZarizeniTabulkaTable.$convertertyp);
  static const VerificationMeta _nazevMeta = const VerificationMeta('nazev');
  @override
  late final GeneratedColumn<String> nazev = GeneratedColumn<String>(
    'nazev',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stavMeta = const VerificationMeta('stav');
  @override
  late final GeneratedColumn<String> stav = GeneratedColumn<String>(
    'stav',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _poznamkaMeta = const VerificationMeta(
    'poznamka',
  );
  @override
  late final GeneratedColumn<String> poznamka = GeneratedColumn<String>(
    'poznamka',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _denniSpotrebaMeta = const VerificationMeta(
    'denniSpotreba',
  );
  @override
  late final GeneratedColumn<double> denniSpotreba = GeneratedColumn<double>(
    'denni_spotreba',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jednotkaMeta = const VerificationMeta(
    'jednotka',
  );
  @override
  late final GeneratedColumn<String> jednotka = GeneratedColumn<String>(
    'jednotka',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    honitbaId,
    typ,
    nazev,
    lat,
    lon,
    stav,
    poznamka,
    denniSpotreba,
    jednotka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'zarizeni';
  @override
  VerificationContext validateIntegrity(
    Insertable<Zarizeni> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vytvoreno')) {
      context.handle(
        _vytvorenoMeta,
        vytvoreno.isAcceptableOrUnknown(data['vytvoreno']!, _vytvorenoMeta),
      );
    }
    if (data.containsKey('zmeneno')) {
      context.handle(
        _zmenenoMeta,
        zmeneno.isAcceptableOrUnknown(data['zmeneno']!, _zmenenoMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('honitba_id')) {
      context.handle(
        _honitbaIdMeta,
        honitbaId.isAcceptableOrUnknown(data['honitba_id']!, _honitbaIdMeta),
      );
    }
    if (data.containsKey('nazev')) {
      context.handle(
        _nazevMeta,
        nazev.isAcceptableOrUnknown(data['nazev']!, _nazevMeta),
      );
    } else if (isInserting) {
      context.missing(_nazevMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    } else if (isInserting) {
      context.missing(_lonMeta);
    }
    if (data.containsKey('stav')) {
      context.handle(
        _stavMeta,
        stav.isAcceptableOrUnknown(data['stav']!, _stavMeta),
      );
    }
    if (data.containsKey('poznamka')) {
      context.handle(
        _poznamkaMeta,
        poznamka.isAcceptableOrUnknown(data['poznamka']!, _poznamkaMeta),
      );
    }
    if (data.containsKey('denni_spotreba')) {
      context.handle(
        _denniSpotrebaMeta,
        denniSpotreba.isAcceptableOrUnknown(
          data['denni_spotreba']!,
          _denniSpotrebaMeta,
        ),
      );
    }
    if (data.containsKey('jednotka')) {
      context.handle(
        _jednotkaMeta,
        jednotka.isAcceptableOrUnknown(data['jednotka']!, _jednotkaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Zarizeni map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Zarizeni(
      vytvoreno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vytvoreno'],
      )!,
      zmeneno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}zmeneno'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      honitbaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}honitba_id'],
      ),
      typ: $ZarizeniTabulkaTable.$convertertyp.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}typ'],
        )!,
      ),
      nazev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nazev'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      )!,
      stav: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stav'],
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
      denniSpotreba: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}denni_spotreba'],
      ),
      jednotka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jednotka'],
      ),
    );
  }

  @override
  $ZarizeniTabulkaTable createAlias(String alias) {
    return $ZarizeniTabulkaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TypZarizeni, String, String> $convertertyp =
      const EnumNameConverter<TypZarizeni>(TypZarizeni.values);
}

class Zarizeni extends DataClass implements Insertable<Zarizeni> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final int? honitbaId;
  final TypZarizeni typ;
  final String nazev;
  final double lat;
  final double lon;
  final String? stav;
  final String? poznamka;

  /// Odhad denní spotřeby pro plánovač doplňování (např. 2 kg za den).
  final double? denniSpotreba;
  final String? jednotka;
  const Zarizeni({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    this.honitbaId,
    required this.typ,
    required this.nazev,
    required this.lat,
    required this.lon,
    this.stav,
    this.poznamka,
    this.denniSpotreba,
    this.jednotka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || honitbaId != null) {
      map['honitba_id'] = Variable<int>(honitbaId);
    }
    {
      map['typ'] = Variable<String>(
        $ZarizeniTabulkaTable.$convertertyp.toSql(typ),
      );
    }
    map['nazev'] = Variable<String>(nazev);
    map['lat'] = Variable<double>(lat);
    map['lon'] = Variable<double>(lon);
    if (!nullToAbsent || stav != null) {
      map['stav'] = Variable<String>(stav);
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    if (!nullToAbsent || denniSpotreba != null) {
      map['denni_spotreba'] = Variable<double>(denniSpotreba);
    }
    if (!nullToAbsent || jednotka != null) {
      map['jednotka'] = Variable<String>(jednotka);
    }
    return map;
  }

  ZarizeniTabulkaCompanion toCompanion(bool nullToAbsent) {
    return ZarizeniTabulkaCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      honitbaId: honitbaId == null && nullToAbsent
          ? const Value.absent()
          : Value(honitbaId),
      typ: Value(typ),
      nazev: Value(nazev),
      lat: Value(lat),
      lon: Value(lon),
      stav: stav == null && nullToAbsent ? const Value.absent() : Value(stav),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
      denniSpotreba: denniSpotreba == null && nullToAbsent
          ? const Value.absent()
          : Value(denniSpotreba),
      jednotka: jednotka == null && nullToAbsent
          ? const Value.absent()
          : Value(jednotka),
    );
  }

  factory Zarizeni.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Zarizeni(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      honitbaId: serializer.fromJson<int?>(json['honitbaId']),
      typ: $ZarizeniTabulkaTable.$convertertyp.fromJson(
        serializer.fromJson<String>(json['typ']),
      ),
      nazev: serializer.fromJson<String>(json['nazev']),
      lat: serializer.fromJson<double>(json['lat']),
      lon: serializer.fromJson<double>(json['lon']),
      stav: serializer.fromJson<String?>(json['stav']),
      poznamka: serializer.fromJson<String?>(json['poznamka']),
      denniSpotreba: serializer.fromJson<double?>(json['denniSpotreba']),
      jednotka: serializer.fromJson<String?>(json['jednotka']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vytvoreno': serializer.toJson<DateTime>(vytvoreno),
      'zmeneno': serializer.toJson<DateTime>(zmeneno),
      'id': serializer.toJson<int>(id),
      'honitbaId': serializer.toJson<int?>(honitbaId),
      'typ': serializer.toJson<String>(
        $ZarizeniTabulkaTable.$convertertyp.toJson(typ),
      ),
      'nazev': serializer.toJson<String>(nazev),
      'lat': serializer.toJson<double>(lat),
      'lon': serializer.toJson<double>(lon),
      'stav': serializer.toJson<String?>(stav),
      'poznamka': serializer.toJson<String?>(poznamka),
      'denniSpotreba': serializer.toJson<double?>(denniSpotreba),
      'jednotka': serializer.toJson<String?>(jednotka),
    };
  }

  Zarizeni copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    Value<int?> honitbaId = const Value.absent(),
    TypZarizeni? typ,
    String? nazev,
    double? lat,
    double? lon,
    Value<String?> stav = const Value.absent(),
    Value<String?> poznamka = const Value.absent(),
    Value<double?> denniSpotreba = const Value.absent(),
    Value<String?> jednotka = const Value.absent(),
  }) => Zarizeni(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    honitbaId: honitbaId.present ? honitbaId.value : this.honitbaId,
    typ: typ ?? this.typ,
    nazev: nazev ?? this.nazev,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
    stav: stav.present ? stav.value : this.stav,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
    denniSpotreba: denniSpotreba.present
        ? denniSpotreba.value
        : this.denniSpotreba,
    jednotka: jednotka.present ? jednotka.value : this.jednotka,
  );
  Zarizeni copyWithCompanion(ZarizeniTabulkaCompanion data) {
    return Zarizeni(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      honitbaId: data.honitbaId.present ? data.honitbaId.value : this.honitbaId,
      typ: data.typ.present ? data.typ.value : this.typ,
      nazev: data.nazev.present ? data.nazev.value : this.nazev,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      stav: data.stav.present ? data.stav.value : this.stav,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
      denniSpotreba: data.denniSpotreba.present
          ? data.denniSpotreba.value
          : this.denniSpotreba,
      jednotka: data.jednotka.present ? data.jednotka.value : this.jednotka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Zarizeni(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaId: $honitbaId, ')
          ..write('typ: $typ, ')
          ..write('nazev: $nazev, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('stav: $stav, ')
          ..write('poznamka: $poznamka, ')
          ..write('denniSpotreba: $denniSpotreba, ')
          ..write('jednotka: $jednotka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    honitbaId,
    typ,
    nazev,
    lat,
    lon,
    stav,
    poznamka,
    denniSpotreba,
    jednotka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Zarizeni &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.honitbaId == this.honitbaId &&
          other.typ == this.typ &&
          other.nazev == this.nazev &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.stav == this.stav &&
          other.poznamka == this.poznamka &&
          other.denniSpotreba == this.denniSpotreba &&
          other.jednotka == this.jednotka);
}

class ZarizeniTabulkaCompanion extends UpdateCompanion<Zarizeni> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<int?> honitbaId;
  final Value<TypZarizeni> typ;
  final Value<String> nazev;
  final Value<double> lat;
  final Value<double> lon;
  final Value<String?> stav;
  final Value<String?> poznamka;
  final Value<double?> denniSpotreba;
  final Value<String?> jednotka;
  const ZarizeniTabulkaCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.honitbaId = const Value.absent(),
    this.typ = const Value.absent(),
    this.nazev = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.stav = const Value.absent(),
    this.poznamka = const Value.absent(),
    this.denniSpotreba = const Value.absent(),
    this.jednotka = const Value.absent(),
  });
  ZarizeniTabulkaCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.honitbaId = const Value.absent(),
    required TypZarizeni typ,
    required String nazev,
    required double lat,
    required double lon,
    this.stav = const Value.absent(),
    this.poznamka = const Value.absent(),
    this.denniSpotreba = const Value.absent(),
    this.jednotka = const Value.absent(),
  }) : typ = Value(typ),
       nazev = Value(nazev),
       lat = Value(lat),
       lon = Value(lon);
  static Insertable<Zarizeni> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<int>? honitbaId,
    Expression<String>? typ,
    Expression<String>? nazev,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<String>? stav,
    Expression<String>? poznamka,
    Expression<double>? denniSpotreba,
    Expression<String>? jednotka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (honitbaId != null) 'honitba_id': honitbaId,
      if (typ != null) 'typ': typ,
      if (nazev != null) 'nazev': nazev,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (stav != null) 'stav': stav,
      if (poznamka != null) 'poznamka': poznamka,
      if (denniSpotreba != null) 'denni_spotreba': denniSpotreba,
      if (jednotka != null) 'jednotka': jednotka,
    });
  }

  ZarizeniTabulkaCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<int?>? honitbaId,
    Value<TypZarizeni>? typ,
    Value<String>? nazev,
    Value<double>? lat,
    Value<double>? lon,
    Value<String?>? stav,
    Value<String?>? poznamka,
    Value<double?>? denniSpotreba,
    Value<String?>? jednotka,
  }) {
    return ZarizeniTabulkaCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      honitbaId: honitbaId ?? this.honitbaId,
      typ: typ ?? this.typ,
      nazev: nazev ?? this.nazev,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      stav: stav ?? this.stav,
      poznamka: poznamka ?? this.poznamka,
      denniSpotreba: denniSpotreba ?? this.denniSpotreba,
      jednotka: jednotka ?? this.jednotka,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vytvoreno.present) {
      map['vytvoreno'] = Variable<DateTime>(vytvoreno.value);
    }
    if (zmeneno.present) {
      map['zmeneno'] = Variable<DateTime>(zmeneno.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (honitbaId.present) {
      map['honitba_id'] = Variable<int>(honitbaId.value);
    }
    if (typ.present) {
      map['typ'] = Variable<String>(
        $ZarizeniTabulkaTable.$convertertyp.toSql(typ.value),
      );
    }
    if (nazev.present) {
      map['nazev'] = Variable<String>(nazev.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (stav.present) {
      map['stav'] = Variable<String>(stav.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    if (denniSpotreba.present) {
      map['denni_spotreba'] = Variable<double>(denniSpotreba.value);
    }
    if (jednotka.present) {
      map['jednotka'] = Variable<String>(jednotka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ZarizeniTabulkaCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaId: $honitbaId, ')
          ..write('typ: $typ, ')
          ..write('nazev: $nazev, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('stav: $stav, ')
          ..write('poznamka: $poznamka, ')
          ..write('denniSpotreba: $denniSpotreba, ')
          ..write('jednotka: $jednotka')
          ..write(')'))
        .toString();
  }
}

class $DoplneniTabulkaTable extends DoplneniTabulka
    with TableInfo<$DoplneniTabulkaTable, Doplneni> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoplneniTabulkaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _vytvorenoMeta = const VerificationMeta(
    'vytvoreno',
  );
  @override
  late final GeneratedColumn<DateTime> vytvoreno = GeneratedColumn<DateTime>(
    'vytvoreno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _zmenenoMeta = const VerificationMeta(
    'zmeneno',
  );
  @override
  late final GeneratedColumn<DateTime> zmeneno = GeneratedColumn<DateTime>(
    'zmeneno',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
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
  static const VerificationMeta _zarizeniIdMeta = const VerificationMeta(
    'zarizeniId',
  );
  @override
  late final GeneratedColumn<int> zarizeniId = GeneratedColumn<int>(
    'zarizeni_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES zarizeni (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _datumMeta = const VerificationMeta('datum');
  @override
  late final GeneratedColumn<DateTime> datum = GeneratedColumn<DateTime>(
    'datum',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialMeta = const VerificationMeta(
    'material',
  );
  @override
  late final GeneratedColumn<String> material = GeneratedColumn<String>(
    'material',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mnozstviMeta = const VerificationMeta(
    'mnozstvi',
  );
  @override
  late final GeneratedColumn<double> mnozstvi = GeneratedColumn<double>(
    'mnozstvi',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jednotkaMeta = const VerificationMeta(
    'jednotka',
  );
  @override
  late final GeneratedColumn<String> jednotka = GeneratedColumn<String>(
    'jednotka',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _zbytekMeta = const VerificationMeta('zbytek');
  @override
  late final GeneratedColumn<double> zbytek = GeneratedColumn<double>(
    'zbytek',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _poznamkaMeta = const VerificationMeta(
    'poznamka',
  );
  @override
  late final GeneratedColumn<String> poznamka = GeneratedColumn<String>(
    'poznamka',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    zarizeniId,
    datum,
    material,
    mnozstvi,
    jednotka,
    zbytek,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doplneni';
  @override
  VerificationContext validateIntegrity(
    Insertable<Doplneni> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vytvoreno')) {
      context.handle(
        _vytvorenoMeta,
        vytvoreno.isAcceptableOrUnknown(data['vytvoreno']!, _vytvorenoMeta),
      );
    }
    if (data.containsKey('zmeneno')) {
      context.handle(
        _zmenenoMeta,
        zmeneno.isAcceptableOrUnknown(data['zmeneno']!, _zmenenoMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('zarizeni_id')) {
      context.handle(
        _zarizeniIdMeta,
        zarizeniId.isAcceptableOrUnknown(data['zarizeni_id']!, _zarizeniIdMeta),
      );
    } else if (isInserting) {
      context.missing(_zarizeniIdMeta);
    }
    if (data.containsKey('datum')) {
      context.handle(
        _datumMeta,
        datum.isAcceptableOrUnknown(data['datum']!, _datumMeta),
      );
    } else if (isInserting) {
      context.missing(_datumMeta);
    }
    if (data.containsKey('material')) {
      context.handle(
        _materialMeta,
        material.isAcceptableOrUnknown(data['material']!, _materialMeta),
      );
    } else if (isInserting) {
      context.missing(_materialMeta);
    }
    if (data.containsKey('mnozstvi')) {
      context.handle(
        _mnozstviMeta,
        mnozstvi.isAcceptableOrUnknown(data['mnozstvi']!, _mnozstviMeta),
      );
    } else if (isInserting) {
      context.missing(_mnozstviMeta);
    }
    if (data.containsKey('jednotka')) {
      context.handle(
        _jednotkaMeta,
        jednotka.isAcceptableOrUnknown(data['jednotka']!, _jednotkaMeta),
      );
    }
    if (data.containsKey('zbytek')) {
      context.handle(
        _zbytekMeta,
        zbytek.isAcceptableOrUnknown(data['zbytek']!, _zbytekMeta),
      );
    }
    if (data.containsKey('poznamka')) {
      context.handle(
        _poznamkaMeta,
        poznamka.isAcceptableOrUnknown(data['poznamka']!, _poznamkaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Doplneni map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Doplneni(
      vytvoreno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vytvoreno'],
      )!,
      zmeneno: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}zmeneno'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      zarizeniId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}zarizeni_id'],
      )!,
      datum: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}datum'],
      )!,
      material: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material'],
      )!,
      mnozstvi: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mnozstvi'],
      )!,
      jednotka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jednotka'],
      )!,
      zbytek: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}zbytek'],
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $DoplneniTabulkaTable createAlias(String alias) {
    return $DoplneniTabulkaTable(attachedDatabase, alias);
  }
}

class Doplneni extends DataClass implements Insertable<Doplneni> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final int zarizeniId;
  final DateTime datum;
  final String material;
  final double mnozstvi;
  final String jednotka;

  /// Kolik zbývalo při kontrole, z toho se upřesní spotřeba.
  final double? zbytek;
  final String? poznamka;
  const Doplneni({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.zarizeniId,
    required this.datum,
    required this.material,
    required this.mnozstvi,
    required this.jednotka,
    this.zbytek,
    this.poznamka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    map['zarizeni_id'] = Variable<int>(zarizeniId);
    map['datum'] = Variable<DateTime>(datum);
    map['material'] = Variable<String>(material);
    map['mnozstvi'] = Variable<double>(mnozstvi);
    map['jednotka'] = Variable<String>(jednotka);
    if (!nullToAbsent || zbytek != null) {
      map['zbytek'] = Variable<double>(zbytek);
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  DoplneniTabulkaCompanion toCompanion(bool nullToAbsent) {
    return DoplneniTabulkaCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      zarizeniId: Value(zarizeniId),
      datum: Value(datum),
      material: Value(material),
      mnozstvi: Value(mnozstvi),
      jednotka: Value(jednotka),
      zbytek: zbytek == null && nullToAbsent
          ? const Value.absent()
          : Value(zbytek),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Doplneni.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Doplneni(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      zarizeniId: serializer.fromJson<int>(json['zarizeniId']),
      datum: serializer.fromJson<DateTime>(json['datum']),
      material: serializer.fromJson<String>(json['material']),
      mnozstvi: serializer.fromJson<double>(json['mnozstvi']),
      jednotka: serializer.fromJson<String>(json['jednotka']),
      zbytek: serializer.fromJson<double?>(json['zbytek']),
      poznamka: serializer.fromJson<String?>(json['poznamka']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vytvoreno': serializer.toJson<DateTime>(vytvoreno),
      'zmeneno': serializer.toJson<DateTime>(zmeneno),
      'id': serializer.toJson<int>(id),
      'zarizeniId': serializer.toJson<int>(zarizeniId),
      'datum': serializer.toJson<DateTime>(datum),
      'material': serializer.toJson<String>(material),
      'mnozstvi': serializer.toJson<double>(mnozstvi),
      'jednotka': serializer.toJson<String>(jednotka),
      'zbytek': serializer.toJson<double?>(zbytek),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Doplneni copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    int? zarizeniId,
    DateTime? datum,
    String? material,
    double? mnozstvi,
    String? jednotka,
    Value<double?> zbytek = const Value.absent(),
    Value<String?> poznamka = const Value.absent(),
  }) => Doplneni(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    zarizeniId: zarizeniId ?? this.zarizeniId,
    datum: datum ?? this.datum,
    material: material ?? this.material,
    mnozstvi: mnozstvi ?? this.mnozstvi,
    jednotka: jednotka ?? this.jednotka,
    zbytek: zbytek.present ? zbytek.value : this.zbytek,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Doplneni copyWithCompanion(DoplneniTabulkaCompanion data) {
    return Doplneni(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      zarizeniId: data.zarizeniId.present
          ? data.zarizeniId.value
          : this.zarizeniId,
      datum: data.datum.present ? data.datum.value : this.datum,
      material: data.material.present ? data.material.value : this.material,
      mnozstvi: data.mnozstvi.present ? data.mnozstvi.value : this.mnozstvi,
      jednotka: data.jednotka.present ? data.jednotka.value : this.jednotka,
      zbytek: data.zbytek.present ? data.zbytek.value : this.zbytek,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Doplneni(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('zarizeniId: $zarizeniId, ')
          ..write('datum: $datum, ')
          ..write('material: $material, ')
          ..write('mnozstvi: $mnozstvi, ')
          ..write('jednotka: $jednotka, ')
          ..write('zbytek: $zbytek, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    zarizeniId,
    datum,
    material,
    mnozstvi,
    jednotka,
    zbytek,
    poznamka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Doplneni &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.zarizeniId == this.zarizeniId &&
          other.datum == this.datum &&
          other.material == this.material &&
          other.mnozstvi == this.mnozstvi &&
          other.jednotka == this.jednotka &&
          other.zbytek == this.zbytek &&
          other.poznamka == this.poznamka);
}

class DoplneniTabulkaCompanion extends UpdateCompanion<Doplneni> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<int> zarizeniId;
  final Value<DateTime> datum;
  final Value<String> material;
  final Value<double> mnozstvi;
  final Value<String> jednotka;
  final Value<double?> zbytek;
  final Value<String?> poznamka;
  const DoplneniTabulkaCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.zarizeniId = const Value.absent(),
    this.datum = const Value.absent(),
    this.material = const Value.absent(),
    this.mnozstvi = const Value.absent(),
    this.jednotka = const Value.absent(),
    this.zbytek = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  DoplneniTabulkaCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required int zarizeniId,
    required DateTime datum,
    required String material,
    required double mnozstvi,
    this.jednotka = const Value.absent(),
    this.zbytek = const Value.absent(),
    this.poznamka = const Value.absent(),
  }) : zarizeniId = Value(zarizeniId),
       datum = Value(datum),
       material = Value(material),
       mnozstvi = Value(mnozstvi);
  static Insertable<Doplneni> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<int>? zarizeniId,
    Expression<DateTime>? datum,
    Expression<String>? material,
    Expression<double>? mnozstvi,
    Expression<String>? jednotka,
    Expression<double>? zbytek,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (zarizeniId != null) 'zarizeni_id': zarizeniId,
      if (datum != null) 'datum': datum,
      if (material != null) 'material': material,
      if (mnozstvi != null) 'mnozstvi': mnozstvi,
      if (jednotka != null) 'jednotka': jednotka,
      if (zbytek != null) 'zbytek': zbytek,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  DoplneniTabulkaCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<int>? zarizeniId,
    Value<DateTime>? datum,
    Value<String>? material,
    Value<double>? mnozstvi,
    Value<String>? jednotka,
    Value<double?>? zbytek,
    Value<String?>? poznamka,
  }) {
    return DoplneniTabulkaCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      zarizeniId: zarizeniId ?? this.zarizeniId,
      datum: datum ?? this.datum,
      material: material ?? this.material,
      mnozstvi: mnozstvi ?? this.mnozstvi,
      jednotka: jednotka ?? this.jednotka,
      zbytek: zbytek ?? this.zbytek,
      poznamka: poznamka ?? this.poznamka,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vytvoreno.present) {
      map['vytvoreno'] = Variable<DateTime>(vytvoreno.value);
    }
    if (zmeneno.present) {
      map['zmeneno'] = Variable<DateTime>(zmeneno.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (zarizeniId.present) {
      map['zarizeni_id'] = Variable<int>(zarizeniId.value);
    }
    if (datum.present) {
      map['datum'] = Variable<DateTime>(datum.value);
    }
    if (material.present) {
      map['material'] = Variable<String>(material.value);
    }
    if (mnozstvi.present) {
      map['mnozstvi'] = Variable<double>(mnozstvi.value);
    }
    if (jednotka.present) {
      map['jednotka'] = Variable<String>(jednotka.value);
    }
    if (zbytek.present) {
      map['zbytek'] = Variable<double>(zbytek.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoplneniTabulkaCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('zarizeniId: $zarizeniId, ')
          ..write('datum: $datum, ')
          ..write('material: $material, ')
          ..write('mnozstvi: $mnozstvi, ')
          ..write('jednotka: $jednotka, ')
          ..write('zbytek: $zbytek, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }
}

abstract class _$Databaze extends GeneratedDatabase {
  _$Databaze(QueryExecutor e) : super(e);
  $DatabazeManager get managers => $DatabazeManager(this);
  late final $HonitbyTable honitby = $HonitbyTable(this);
  late final $ZonyTable zony = $ZonyTable(this);
  late final $ZarizeniTabulkaTable zarizeniTabulka = $ZarizeniTabulkaTable(
    this,
  );
  late final $DoplneniTabulkaTable doplneniTabulka = $DoplneniTabulkaTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    honitby,
    zony,
    zarizeniTabulka,
    doplneniTabulka,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'honitby',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('zony', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'honitby',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('zarizeni', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'zarizeni',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('doplneni', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$HonitbyTableCreateCompanionBuilder = HonitbyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  required String nazev,
  Value<String?> kod,
  Value<TypHonitby> typ,
  Value<String?> hraniceGeojson,
  Value<double?> vymeraHa,
  Value<String?> poznamka,
});
typedef $$HonitbyTableUpdateCompanionBuilder = HonitbyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  Value<String> nazev,
  Value<String?> kod,
  Value<TypHonitby> typ,
  Value<String?> hraniceGeojson,
  Value<double?> vymeraHa,
  Value<String?> poznamka,
});

final class $$HonitbyTableReferences
    extends BaseReferences<_$Databaze, $HonitbyTable, Honitba> {
  $$HonitbyTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ZonyTable, List<Zona>> _zonyRefsTable(
    _$Databaze db,
  ) => MultiTypedResultKey.fromTable(
    db.zony,
    aliasName: 'honitby__id__zony__honitba_id',
  );

  $$ZonyTableProcessedTableManager get zonyRefs {
    final manager = $$ZonyTableTableManager(
      $_db,
      $_db.zony,
    ).filter((f) => f.honitbaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_zonyRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ZarizeniTabulkaTable, List<Zarizeni>>
  _zarizeniTabulkaRefsTable(_$Databaze db) => MultiTypedResultKey.fromTable(
    db.zarizeniTabulka,
    aliasName: 'honitby__id__zarizeni__honitba_id',
  );

  $$ZarizeniTabulkaTableProcessedTableManager get zarizeniTabulkaRefs {
    final manager = $$ZarizeniTabulkaTableTableManager(
      $_db,
      $_db.zarizeniTabulka,
    ).filter((f) => f.honitbaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _zarizeniTabulkaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HonitbyTableFilterComposer extends Composer<_$Databaze, $HonitbyTable> {
  $$HonitbyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get vytvoreno => $composableBuilder(
    column: $table.vytvoreno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get zmeneno => $composableBuilder(
    column: $table.zmeneno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nazev => $composableBuilder(
    column: $table.nazev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kod => $composableBuilder(
    column: $table.kod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TypHonitby, TypHonitby, String> get typ =>
      $composableBuilder(
        column: $table.typ,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get hraniceGeojson => $composableBuilder(
    column: $table.hraniceGeojson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vymeraHa => $composableBuilder(
    column: $table.vymeraHa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> zonyRefs(
    Expression<bool> Function($$ZonyTableFilterComposer f) f,
  ) {
    final $$ZonyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.zony,
      getReferencedColumn: (t) => t.honitbaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZonyTableFilterComposer(
            $db: $db,
            $table: $db.zony,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> zarizeniTabulkaRefs(
    Expression<bool> Function($$ZarizeniTabulkaTableFilterComposer f) f,
  ) {
    final $$ZarizeniTabulkaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.zarizeniTabulka,
      getReferencedColumn: (t) => t.honitbaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZarizeniTabulkaTableFilterComposer(
            $db: $db,
            $table: $db.zarizeniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HonitbyTableOrderingComposer
    extends Composer<_$Databaze, $HonitbyTable> {
  $$HonitbyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get vytvoreno => $composableBuilder(
    column: $table.vytvoreno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get zmeneno => $composableBuilder(
    column: $table.zmeneno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nazev => $composableBuilder(
    column: $table.nazev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kod => $composableBuilder(
    column: $table.kod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typ => $composableBuilder(
    column: $table.typ,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hraniceGeojson => $composableBuilder(
    column: $table.hraniceGeojson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vymeraHa => $composableBuilder(
    column: $table.vymeraHa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HonitbyTableAnnotationComposer
    extends Composer<_$Databaze, $HonitbyTable> {
  $$HonitbyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get vytvoreno =>
      $composableBuilder(column: $table.vytvoreno, builder: (column) => column);

  GeneratedColumn<DateTime> get zmeneno =>
      $composableBuilder(column: $table.zmeneno, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nazev =>
      $composableBuilder(column: $table.nazev, builder: (column) => column);

  GeneratedColumn<String> get kod =>
      $composableBuilder(column: $table.kod, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TypHonitby, String> get typ =>
      $composableBuilder(column: $table.typ, builder: (column) => column);

  GeneratedColumn<String> get hraniceGeojson => $composableBuilder(
    column: $table.hraniceGeojson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vymeraHa =>
      $composableBuilder(column: $table.vymeraHa, builder: (column) => column);

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);

  Expression<T> zonyRefs<T extends Object>(
    Expression<T> Function($$ZonyTableAnnotationComposer a) f,
  ) {
    final $$ZonyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.zony,
      getReferencedColumn: (t) => t.honitbaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZonyTableAnnotationComposer(
            $db: $db,
            $table: $db.zony,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> zarizeniTabulkaRefs<T extends Object>(
    Expression<T> Function($$ZarizeniTabulkaTableAnnotationComposer a) f,
  ) {
    final $$ZarizeniTabulkaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.zarizeniTabulka,
      getReferencedColumn: (t) => t.honitbaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZarizeniTabulkaTableAnnotationComposer(
            $db: $db,
            $table: $db.zarizeniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HonitbyTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $HonitbyTable,
          Honitba,
          $$HonitbyTableFilterComposer,
          $$HonitbyTableOrderingComposer,
          $$HonitbyTableAnnotationComposer,
          $$HonitbyTableCreateCompanionBuilder,
          $$HonitbyTableUpdateCompanionBuilder,
          (Honitba, $$HonitbyTableReferences),
          Honitba,
          PrefetchHooks Function({bool zonyRefs, bool zarizeniTabulkaRefs})
        > {
  $$HonitbyTableTableManager(_$Databaze db, $HonitbyTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HonitbyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HonitbyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HonitbyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> nazev = const Value.absent(),
                Value<String?> kod = const Value.absent(),
                Value<TypHonitby> typ = const Value.absent(),
                Value<String?> hraniceGeojson = const Value.absent(),
                Value<double?> vymeraHa = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => HonitbyCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                nazev: nazev,
                kod: kod,
                typ: typ,
                hraniceGeojson: hraniceGeojson,
                vymeraHa: vymeraHa,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String nazev,
                Value<String?> kod = const Value.absent(),
                Value<TypHonitby> typ = const Value.absent(),
                Value<String?> hraniceGeojson = const Value.absent(),
                Value<double?> vymeraHa = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => HonitbyCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                nazev: nazev,
                kod: kod,
                typ: typ,
                hraniceGeojson: hraniceGeojson,
                vymeraHa: vymeraHa,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HonitbyTable, Honitba>(table),
                  $$HonitbyTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({zonyRefs = false, zarizeniTabulkaRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (zonyRefs) db.zony,
                    if (zarizeniTabulkaRefs) db.zarizeniTabulka,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (zonyRefs)
                        await $_getPrefetchedDataByColumns<
                          Honitba,
                          $HonitbyTable,
                          Zona,
                          $ZonyTable
                        >(
                          currentTable: table,
                          referencedTable: $$HonitbyTableReferences
                              ._zonyRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HonitbyTableReferences(db, table, p0).zonyRefs,
                          currentColumn: 'id',
                          referencedColumn: 'honitba_id',
                          typedResults: items,
                        ),
                      if (zarizeniTabulkaRefs)
                        await $_getPrefetchedDataByColumns<
                          Honitba,
                          $HonitbyTable,
                          Zarizeni,
                          $ZarizeniTabulkaTable
                        >(
                          currentTable: table,
                          referencedTable: $$HonitbyTableReferences
                              ._zarizeniTabulkaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HonitbyTableReferences(
                                db,
                                table,
                                p0,
                              ).zarizeniTabulkaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'honitba_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$HonitbyTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $HonitbyTable,
      Honitba,
      $$HonitbyTableFilterComposer,
      $$HonitbyTableOrderingComposer,
      $$HonitbyTableAnnotationComposer,
      $$HonitbyTableCreateCompanionBuilder,
      $$HonitbyTableUpdateCompanionBuilder,
      (Honitba, $$HonitbyTableReferences),
      Honitba,
      PrefetchHooks Function({bool zonyRefs, bool zarizeniTabulkaRefs})
    >;
typedef $$ZonyTableCreateCompanionBuilder = ZonyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  required int honitbaId,
  required String nazev,
  required TypZony typ,
  required String polygonGeojson,
  Value<int?> barva,
  Value<String?> poznamka,
});
typedef $$ZonyTableUpdateCompanionBuilder = ZonyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  Value<int> honitbaId,
  Value<String> nazev,
  Value<TypZony> typ,
  Value<String> polygonGeojson,
  Value<int?> barva,
  Value<String?> poznamka,
});

final class $$ZonyTableReferences
    extends BaseReferences<_$Databaze, $ZonyTable, Zona> {
  $$ZonyTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HonitbyTable _honitbaIdTable(_$Databaze db) =>
      db.honitby.createAlias('zony__honitba_id__honitby__id');

  $$HonitbyTableProcessedTableManager get honitbaId {
    final $_column = $_itemColumn<int>('honitba_id')!;

    final manager = $$HonitbyTableTableManager(
      $_db,
      $_db.honitby,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_honitbaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ZonyTableFilterComposer extends Composer<_$Databaze, $ZonyTable> {
  $$ZonyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get vytvoreno => $composableBuilder(
    column: $table.vytvoreno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get zmeneno => $composableBuilder(
    column: $table.zmeneno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nazev => $composableBuilder(
    column: $table.nazev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TypZony, TypZony, String> get typ =>
      $composableBuilder(
        column: $table.typ,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get polygonGeojson => $composableBuilder(
    column: $table.polygonGeojson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get barva => $composableBuilder(
    column: $table.barva,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );

  $$HonitbyTableFilterComposer get honitbaId {
    final $$HonitbyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.honitbaId,
      referencedTable: $db.honitby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HonitbyTableFilterComposer(
            $db: $db,
            $table: $db.honitby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ZonyTableOrderingComposer extends Composer<_$Databaze, $ZonyTable> {
  $$ZonyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get vytvoreno => $composableBuilder(
    column: $table.vytvoreno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get zmeneno => $composableBuilder(
    column: $table.zmeneno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nazev => $composableBuilder(
    column: $table.nazev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typ => $composableBuilder(
    column: $table.typ,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polygonGeojson => $composableBuilder(
    column: $table.polygonGeojson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get barva => $composableBuilder(
    column: $table.barva,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );

  $$HonitbyTableOrderingComposer get honitbaId {
    final $$HonitbyTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.honitbaId,
      referencedTable: $db.honitby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HonitbyTableOrderingComposer(
            $db: $db,
            $table: $db.honitby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ZonyTableAnnotationComposer extends Composer<_$Databaze, $ZonyTable> {
  $$ZonyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get vytvoreno =>
      $composableBuilder(column: $table.vytvoreno, builder: (column) => column);

  GeneratedColumn<DateTime> get zmeneno =>
      $composableBuilder(column: $table.zmeneno, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nazev =>
      $composableBuilder(column: $table.nazev, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TypZony, String> get typ =>
      $composableBuilder(column: $table.typ, builder: (column) => column);

  GeneratedColumn<String> get polygonGeojson => $composableBuilder(
    column: $table.polygonGeojson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get barva =>
      $composableBuilder(column: $table.barva, builder: (column) => column);

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);

  $$HonitbyTableAnnotationComposer get honitbaId {
    final $$HonitbyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.honitbaId,
      referencedTable: $db.honitby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HonitbyTableAnnotationComposer(
            $db: $db,
            $table: $db.honitby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ZonyTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $ZonyTable,
          Zona,
          $$ZonyTableFilterComposer,
          $$ZonyTableOrderingComposer,
          $$ZonyTableAnnotationComposer,
          $$ZonyTableCreateCompanionBuilder,
          $$ZonyTableUpdateCompanionBuilder,
          (Zona, $$ZonyTableReferences),
          Zona,
          PrefetchHooks Function({bool honitbaId})
        > {
  $$ZonyTableTableManager(_$Databaze db, $ZonyTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ZonyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ZonyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ZonyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> honitbaId = const Value.absent(),
                Value<String> nazev = const Value.absent(),
                Value<TypZony> typ = const Value.absent(),
                Value<String> polygonGeojson = const Value.absent(),
                Value<int?> barva = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => ZonyCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaId: honitbaId,
                nazev: nazev,
                typ: typ,
                polygonGeojson: polygonGeojson,
                barva: barva,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int honitbaId,
                required String nazev,
                required TypZony typ,
                required String polygonGeojson,
                Value<int?> barva = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => ZonyCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaId: honitbaId,
                nazev: nazev,
                typ: typ,
                polygonGeojson: polygonGeojson,
                barva: barva,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ZonyTable, Zona>(table),
                  $$ZonyTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({honitbaId = false}) {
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
                    if (honitbaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.honitbaId,
                        referencedTable: $$ZonyTableReferences._honitbaIdTable(
                          db,
                        ),
                        referencedColumn: $$ZonyTableReferences
                            ._honitbaIdTable(db)
                            .id,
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

typedef $$ZonyTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $ZonyTable,
      Zona,
      $$ZonyTableFilterComposer,
      $$ZonyTableOrderingComposer,
      $$ZonyTableAnnotationComposer,
      $$ZonyTableCreateCompanionBuilder,
      $$ZonyTableUpdateCompanionBuilder,
      (Zona, $$ZonyTableReferences),
      Zona,
      PrefetchHooks Function({bool honitbaId})
    >;
typedef $$ZarizeniTabulkaTableCreateCompanionBuilder =
    ZarizeniTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      Value<int?> honitbaId,
      required TypZarizeni typ,
      required String nazev,
      required double lat,
      required double lon,
      Value<String?> stav,
      Value<String?> poznamka,
      Value<double?> denniSpotreba,
      Value<String?> jednotka,
    });
typedef $$ZarizeniTabulkaTableUpdateCompanionBuilder =
    ZarizeniTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      Value<int?> honitbaId,
      Value<TypZarizeni> typ,
      Value<String> nazev,
      Value<double> lat,
      Value<double> lon,
      Value<String?> stav,
      Value<String?> poznamka,
      Value<double?> denniSpotreba,
      Value<String?> jednotka,
    });

final class $$ZarizeniTabulkaTableReferences
    extends BaseReferences<_$Databaze, $ZarizeniTabulkaTable, Zarizeni> {
  $$ZarizeniTabulkaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HonitbyTable _honitbaIdTable(_$Databaze db) =>
      db.honitby.createAlias('zarizeni__honitba_id__honitby__id');

  $$HonitbyTableProcessedTableManager? get honitbaId {
    final $_column = $_itemColumn<int>('honitba_id');
    if ($_column == null) return null;
    final manager = $$HonitbyTableTableManager(
      $_db,
      $_db.honitby,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_honitbaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DoplneniTabulkaTable, List<Doplneni>>
  _doplneniTabulkaRefsTable(_$Databaze db) => MultiTypedResultKey.fromTable(
    db.doplneniTabulka,
    aliasName: 'zarizeni__id__doplneni__zarizeni_id',
  );

  $$DoplneniTabulkaTableProcessedTableManager get doplneniTabulkaRefs {
    final manager = $$DoplneniTabulkaTableTableManager(
      $_db,
      $_db.doplneniTabulka,
    ).filter((f) => f.zarizeniId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _doplneniTabulkaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ZarizeniTabulkaTableFilterComposer
    extends Composer<_$Databaze, $ZarizeniTabulkaTable> {
  $$ZarizeniTabulkaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get vytvoreno => $composableBuilder(
    column: $table.vytvoreno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get zmeneno => $composableBuilder(
    column: $table.zmeneno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TypZarizeni, TypZarizeni, String> get typ =>
      $composableBuilder(
        column: $table.typ,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get nazev => $composableBuilder(
    column: $table.nazev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stav => $composableBuilder(
    column: $table.stav,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get denniSpotreba => $composableBuilder(
    column: $table.denniSpotreba,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jednotka => $composableBuilder(
    column: $table.jednotka,
    builder: (column) => ColumnFilters(column),
  );

  $$HonitbyTableFilterComposer get honitbaId {
    final $$HonitbyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.honitbaId,
      referencedTable: $db.honitby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HonitbyTableFilterComposer(
            $db: $db,
            $table: $db.honitby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> doplneniTabulkaRefs(
    Expression<bool> Function($$DoplneniTabulkaTableFilterComposer f) f,
  ) {
    final $$DoplneniTabulkaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doplneniTabulka,
      getReferencedColumn: (t) => t.zarizeniId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoplneniTabulkaTableFilterComposer(
            $db: $db,
            $table: $db.doplneniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ZarizeniTabulkaTableOrderingComposer
    extends Composer<_$Databaze, $ZarizeniTabulkaTable> {
  $$ZarizeniTabulkaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get vytvoreno => $composableBuilder(
    column: $table.vytvoreno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get zmeneno => $composableBuilder(
    column: $table.zmeneno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typ => $composableBuilder(
    column: $table.typ,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nazev => $composableBuilder(
    column: $table.nazev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stav => $composableBuilder(
    column: $table.stav,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get denniSpotreba => $composableBuilder(
    column: $table.denniSpotreba,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jednotka => $composableBuilder(
    column: $table.jednotka,
    builder: (column) => ColumnOrderings(column),
  );

  $$HonitbyTableOrderingComposer get honitbaId {
    final $$HonitbyTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.honitbaId,
      referencedTable: $db.honitby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HonitbyTableOrderingComposer(
            $db: $db,
            $table: $db.honitby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ZarizeniTabulkaTableAnnotationComposer
    extends Composer<_$Databaze, $ZarizeniTabulkaTable> {
  $$ZarizeniTabulkaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get vytvoreno =>
      $composableBuilder(column: $table.vytvoreno, builder: (column) => column);

  GeneratedColumn<DateTime> get zmeneno =>
      $composableBuilder(column: $table.zmeneno, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TypZarizeni, String> get typ =>
      $composableBuilder(column: $table.typ, builder: (column) => column);

  GeneratedColumn<String> get nazev =>
      $composableBuilder(column: $table.nazev, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<String> get stav =>
      $composableBuilder(column: $table.stav, builder: (column) => column);

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);

  GeneratedColumn<double> get denniSpotreba => $composableBuilder(
    column: $table.denniSpotreba,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jednotka =>
      $composableBuilder(column: $table.jednotka, builder: (column) => column);

  $$HonitbyTableAnnotationComposer get honitbaId {
    final $$HonitbyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.honitbaId,
      referencedTable: $db.honitby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HonitbyTableAnnotationComposer(
            $db: $db,
            $table: $db.honitby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> doplneniTabulkaRefs<T extends Object>(
    Expression<T> Function($$DoplneniTabulkaTableAnnotationComposer a) f,
  ) {
    final $$DoplneniTabulkaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doplneniTabulka,
      getReferencedColumn: (t) => t.zarizeniId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoplneniTabulkaTableAnnotationComposer(
            $db: $db,
            $table: $db.doplneniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ZarizeniTabulkaTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $ZarizeniTabulkaTable,
          Zarizeni,
          $$ZarizeniTabulkaTableFilterComposer,
          $$ZarizeniTabulkaTableOrderingComposer,
          $$ZarizeniTabulkaTableAnnotationComposer,
          $$ZarizeniTabulkaTableCreateCompanionBuilder,
          $$ZarizeniTabulkaTableUpdateCompanionBuilder,
          (Zarizeni, $$ZarizeniTabulkaTableReferences),
          Zarizeni,
          PrefetchHooks Function({bool honitbaId, bool doplneniTabulkaRefs})
        > {
  $$ZarizeniTabulkaTableTableManager(_$Databaze db, $ZarizeniTabulkaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ZarizeniTabulkaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ZarizeniTabulkaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ZarizeniTabulkaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int?> honitbaId = const Value.absent(),
                Value<TypZarizeni> typ = const Value.absent(),
                Value<String> nazev = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lon = const Value.absent(),
                Value<String?> stav = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
                Value<double?> denniSpotreba = const Value.absent(),
                Value<String?> jednotka = const Value.absent(),
              }) => ZarizeniTabulkaCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaId: honitbaId,
                typ: typ,
                nazev: nazev,
                lat: lat,
                lon: lon,
                stav: stav,
                poznamka: poznamka,
                denniSpotreba: denniSpotreba,
                jednotka: jednotka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int?> honitbaId = const Value.absent(),
                required TypZarizeni typ,
                required String nazev,
                required double lat,
                required double lon,
                Value<String?> stav = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
                Value<double?> denniSpotreba = const Value.absent(),
                Value<String?> jednotka = const Value.absent(),
              }) => ZarizeniTabulkaCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaId: honitbaId,
                typ: typ,
                nazev: nazev,
                lat: lat,
                lon: lon,
                stav: stav,
                poznamka: poznamka,
                denniSpotreba: denniSpotreba,
                jednotka: jednotka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ZarizeniTabulkaTable, Zarizeni>(table),
                  $$ZarizeniTabulkaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({honitbaId = false, doplneniTabulkaRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (doplneniTabulkaRefs) db.doplneniTabulka,
                  ],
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
                        if (honitbaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.honitbaId,
                            referencedTable: $$ZarizeniTabulkaTableReferences
                                ._honitbaIdTable(db),
                            referencedColumn: $$ZarizeniTabulkaTableReferences
                                ._honitbaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (doplneniTabulkaRefs)
                        await $_getPrefetchedDataByColumns<
                          Zarizeni,
                          $ZarizeniTabulkaTable,
                          Doplneni,
                          $DoplneniTabulkaTable
                        >(
                          currentTable: table,
                          referencedTable: $$ZarizeniTabulkaTableReferences
                              ._doplneniTabulkaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ZarizeniTabulkaTableReferences(
                                db,
                                table,
                                p0,
                              ).doplneniTabulkaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'zarizeni_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ZarizeniTabulkaTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $ZarizeniTabulkaTable,
      Zarizeni,
      $$ZarizeniTabulkaTableFilterComposer,
      $$ZarizeniTabulkaTableOrderingComposer,
      $$ZarizeniTabulkaTableAnnotationComposer,
      $$ZarizeniTabulkaTableCreateCompanionBuilder,
      $$ZarizeniTabulkaTableUpdateCompanionBuilder,
      (Zarizeni, $$ZarizeniTabulkaTableReferences),
      Zarizeni,
      PrefetchHooks Function({bool honitbaId, bool doplneniTabulkaRefs})
    >;
typedef $$DoplneniTabulkaTableCreateCompanionBuilder =
    DoplneniTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      required int zarizeniId,
      required DateTime datum,
      required String material,
      required double mnozstvi,
      Value<String> jednotka,
      Value<double?> zbytek,
      Value<String?> poznamka,
    });
typedef $$DoplneniTabulkaTableUpdateCompanionBuilder =
    DoplneniTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      Value<int> zarizeniId,
      Value<DateTime> datum,
      Value<String> material,
      Value<double> mnozstvi,
      Value<String> jednotka,
      Value<double?> zbytek,
      Value<String?> poznamka,
    });

final class $$DoplneniTabulkaTableReferences
    extends BaseReferences<_$Databaze, $DoplneniTabulkaTable, Doplneni> {
  $$DoplneniTabulkaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ZarizeniTabulkaTable _zarizeniIdTable(_$Databaze db) =>
      db.zarizeniTabulka.createAlias('doplneni__zarizeni_id__zarizeni__id');

  $$ZarizeniTabulkaTableProcessedTableManager get zarizeniId {
    final $_column = $_itemColumn<int>('zarizeni_id')!;

    final manager = $$ZarizeniTabulkaTableTableManager(
      $_db,
      $_db.zarizeniTabulka,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_zarizeniIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DoplneniTabulkaTableFilterComposer
    extends Composer<_$Databaze, $DoplneniTabulkaTable> {
  $$DoplneniTabulkaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get vytvoreno => $composableBuilder(
    column: $table.vytvoreno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get zmeneno => $composableBuilder(
    column: $table.zmeneno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get datum => $composableBuilder(
    column: $table.datum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mnozstvi => $composableBuilder(
    column: $table.mnozstvi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jednotka => $composableBuilder(
    column: $table.jednotka,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get zbytek => $composableBuilder(
    column: $table.zbytek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );

  $$ZarizeniTabulkaTableFilterComposer get zarizeniId {
    final $$ZarizeniTabulkaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.zarizeniId,
      referencedTable: $db.zarizeniTabulka,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZarizeniTabulkaTableFilterComposer(
            $db: $db,
            $table: $db.zarizeniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoplneniTabulkaTableOrderingComposer
    extends Composer<_$Databaze, $DoplneniTabulkaTable> {
  $$DoplneniTabulkaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get vytvoreno => $composableBuilder(
    column: $table.vytvoreno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get zmeneno => $composableBuilder(
    column: $table.zmeneno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get datum => $composableBuilder(
    column: $table.datum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mnozstvi => $composableBuilder(
    column: $table.mnozstvi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jednotka => $composableBuilder(
    column: $table.jednotka,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get zbytek => $composableBuilder(
    column: $table.zbytek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );

  $$ZarizeniTabulkaTableOrderingComposer get zarizeniId {
    final $$ZarizeniTabulkaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.zarizeniId,
      referencedTable: $db.zarizeniTabulka,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZarizeniTabulkaTableOrderingComposer(
            $db: $db,
            $table: $db.zarizeniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoplneniTabulkaTableAnnotationComposer
    extends Composer<_$Databaze, $DoplneniTabulkaTable> {
  $$DoplneniTabulkaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get vytvoreno =>
      $composableBuilder(column: $table.vytvoreno, builder: (column) => column);

  GeneratedColumn<DateTime> get zmeneno =>
      $composableBuilder(column: $table.zmeneno, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get datum =>
      $composableBuilder(column: $table.datum, builder: (column) => column);

  GeneratedColumn<String> get material =>
      $composableBuilder(column: $table.material, builder: (column) => column);

  GeneratedColumn<double> get mnozstvi =>
      $composableBuilder(column: $table.mnozstvi, builder: (column) => column);

  GeneratedColumn<String> get jednotka =>
      $composableBuilder(column: $table.jednotka, builder: (column) => column);

  GeneratedColumn<double> get zbytek =>
      $composableBuilder(column: $table.zbytek, builder: (column) => column);

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);

  $$ZarizeniTabulkaTableAnnotationComposer get zarizeniId {
    final $$ZarizeniTabulkaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.zarizeniId,
      referencedTable: $db.zarizeniTabulka,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZarizeniTabulkaTableAnnotationComposer(
            $db: $db,
            $table: $db.zarizeniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoplneniTabulkaTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $DoplneniTabulkaTable,
          Doplneni,
          $$DoplneniTabulkaTableFilterComposer,
          $$DoplneniTabulkaTableOrderingComposer,
          $$DoplneniTabulkaTableAnnotationComposer,
          $$DoplneniTabulkaTableCreateCompanionBuilder,
          $$DoplneniTabulkaTableUpdateCompanionBuilder,
          (Doplneni, $$DoplneniTabulkaTableReferences),
          Doplneni,
          PrefetchHooks Function({bool zarizeniId})
        > {
  $$DoplneniTabulkaTableTableManager(_$Databaze db, $DoplneniTabulkaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoplneniTabulkaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoplneniTabulkaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoplneniTabulkaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> zarizeniId = const Value.absent(),
                Value<DateTime> datum = const Value.absent(),
                Value<String> material = const Value.absent(),
                Value<double> mnozstvi = const Value.absent(),
                Value<String> jednotka = const Value.absent(),
                Value<double?> zbytek = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => DoplneniTabulkaCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                zarizeniId: zarizeniId,
                datum: datum,
                material: material,
                mnozstvi: mnozstvi,
                jednotka: jednotka,
                zbytek: zbytek,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int zarizeniId,
                required DateTime datum,
                required String material,
                required double mnozstvi,
                Value<String> jednotka = const Value.absent(),
                Value<double?> zbytek = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => DoplneniTabulkaCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                zarizeniId: zarizeniId,
                datum: datum,
                material: material,
                mnozstvi: mnozstvi,
                jednotka: jednotka,
                zbytek: zbytek,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DoplneniTabulkaTable, Doplneni>(table),
                  $$DoplneniTabulkaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({zarizeniId = false}) {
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
                    if (zarizeniId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.zarizeniId,
                        referencedTable: $$DoplneniTabulkaTableReferences
                            ._zarizeniIdTable(db),
                        referencedColumn: $$DoplneniTabulkaTableReferences
                            ._zarizeniIdTable(db)
                            .id,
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

typedef $$DoplneniTabulkaTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $DoplneniTabulkaTable,
      Doplneni,
      $$DoplneniTabulkaTableFilterComposer,
      $$DoplneniTabulkaTableOrderingComposer,
      $$DoplneniTabulkaTableAnnotationComposer,
      $$DoplneniTabulkaTableCreateCompanionBuilder,
      $$DoplneniTabulkaTableUpdateCompanionBuilder,
      (Doplneni, $$DoplneniTabulkaTableReferences),
      Doplneni,
      PrefetchHooks Function({bool zarizeniId})
    >;

class $DatabazeManager {
  final _$Databaze _db;
  $DatabazeManager(this._db);
  $$HonitbyTableTableManager get honitby =>
      $$HonitbyTableTableManager(_db, _db.honitby);
  $$ZonyTableTableManager get zony => $$ZonyTableTableManager(_db, _db.zony);
  $$ZarizeniTabulkaTableTableManager get zarizeniTabulka =>
      $$ZarizeniTabulkaTableTableManager(_db, _db.zarizeniTabulka);
  $$DoplneniTabulkaTableTableManager get doplneniTabulka =>
      $$DoplneniTabulkaTableTableManager(_db, _db.doplneniTabulka);
}
