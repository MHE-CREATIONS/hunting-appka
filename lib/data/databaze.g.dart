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
  static const VerificationMeta _uzivatelNazevMeta = const VerificationMeta(
    'uzivatelNazev',
  );
  @override
  late final GeneratedColumn<String> uzivatelNazev = GeneratedColumn<String>(
    'uzivatel_nazev',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uzivatelAdresaMeta = const VerificationMeta(
    'uzivatelAdresa',
  );
  @override
  late final GeneratedColumn<String> uzivatelAdresa = GeneratedColumn<String>(
    'uzivatel_adresa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uzivatelPscMeta = const VerificationMeta(
    'uzivatelPsc',
  );
  @override
  late final GeneratedColumn<String> uzivatelPsc = GeneratedColumn<String>(
    'uzivatel_psc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uzivatelIcMeta = const VerificationMeta(
    'uzivatelIc',
  );
  @override
  late final GeneratedColumn<String> uzivatelIc = GeneratedColumn<String>(
    'uzivatel_ic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uzivatelDicMeta = const VerificationMeta(
    'uzivatelDic',
  );
  @override
  late final GeneratedColumn<String> uzivatelDic = GeneratedColumn<String>(
    'uzivatel_dic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uzivatelTelefonMeta = const VerificationMeta(
    'uzivatelTelefon',
  );
  @override
  late final GeneratedColumn<String> uzivatelTelefon = GeneratedColumn<String>(
    'uzivatel_telefon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uzivatelEmailMeta = const VerificationMeta(
    'uzivatelEmail',
  );
  @override
  late final GeneratedColumn<String> uzivatelEmail = GeneratedColumn<String>(
    'uzivatel_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _okresMeta = const VerificationMeta('okres');
  @override
  late final GeneratedColumn<String> okres = GeneratedColumn<String>(
    'okres',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    uzivatelNazev,
    uzivatelAdresa,
    uzivatelPsc,
    uzivatelIc,
    uzivatelDic,
    uzivatelTelefon,
    uzivatelEmail,
    okres,
    barva,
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
    if (data.containsKey('uzivatel_nazev')) {
      context.handle(
        _uzivatelNazevMeta,
        uzivatelNazev.isAcceptableOrUnknown(
          data['uzivatel_nazev']!,
          _uzivatelNazevMeta,
        ),
      );
    }
    if (data.containsKey('uzivatel_adresa')) {
      context.handle(
        _uzivatelAdresaMeta,
        uzivatelAdresa.isAcceptableOrUnknown(
          data['uzivatel_adresa']!,
          _uzivatelAdresaMeta,
        ),
      );
    }
    if (data.containsKey('uzivatel_psc')) {
      context.handle(
        _uzivatelPscMeta,
        uzivatelPsc.isAcceptableOrUnknown(
          data['uzivatel_psc']!,
          _uzivatelPscMeta,
        ),
      );
    }
    if (data.containsKey('uzivatel_ic')) {
      context.handle(
        _uzivatelIcMeta,
        uzivatelIc.isAcceptableOrUnknown(data['uzivatel_ic']!, _uzivatelIcMeta),
      );
    }
    if (data.containsKey('uzivatel_dic')) {
      context.handle(
        _uzivatelDicMeta,
        uzivatelDic.isAcceptableOrUnknown(
          data['uzivatel_dic']!,
          _uzivatelDicMeta,
        ),
      );
    }
    if (data.containsKey('uzivatel_telefon')) {
      context.handle(
        _uzivatelTelefonMeta,
        uzivatelTelefon.isAcceptableOrUnknown(
          data['uzivatel_telefon']!,
          _uzivatelTelefonMeta,
        ),
      );
    }
    if (data.containsKey('uzivatel_email')) {
      context.handle(
        _uzivatelEmailMeta,
        uzivatelEmail.isAcceptableOrUnknown(
          data['uzivatel_email']!,
          _uzivatelEmailMeta,
        ),
      );
    }
    if (data.containsKey('okres')) {
      context.handle(
        _okresMeta,
        okres.isAcceptableOrUnknown(data['okres']!, _okresMeta),
      );
    }
    if (data.containsKey('barva')) {
      context.handle(
        _barvaMeta,
        barva.isAcceptableOrUnknown(data['barva']!, _barvaMeta),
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
      uzivatelNazev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uzivatel_nazev'],
      ),
      uzivatelAdresa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uzivatel_adresa'],
      ),
      uzivatelPsc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uzivatel_psc'],
      ),
      uzivatelIc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uzivatel_ic'],
      ),
      uzivatelDic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uzivatel_dic'],
      ),
      uzivatelTelefon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uzivatel_telefon'],
      ),
      uzivatelEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uzivatel_email'],
      ),
      okres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}okres'],
      ),
      barva: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}barva'],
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
  final String? uzivatelNazev;
  final String? uzivatelAdresa;
  final String? uzivatelPsc;
  final String? uzivatelIc;
  final String? uzivatelDic;
  final String? uzivatelTelefon;
  final String? uzivatelEmail;
  final String? okres;

  /// Barva hranice na mapě jako ARGB číslo (od verze schématu 4).
  final int? barva;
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
    this.uzivatelNazev,
    this.uzivatelAdresa,
    this.uzivatelPsc,
    this.uzivatelIc,
    this.uzivatelDic,
    this.uzivatelTelefon,
    this.uzivatelEmail,
    this.okres,
    this.barva,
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
    if (!nullToAbsent || uzivatelNazev != null) {
      map['uzivatel_nazev'] = Variable<String>(uzivatelNazev);
    }
    if (!nullToAbsent || uzivatelAdresa != null) {
      map['uzivatel_adresa'] = Variable<String>(uzivatelAdresa);
    }
    if (!nullToAbsent || uzivatelPsc != null) {
      map['uzivatel_psc'] = Variable<String>(uzivatelPsc);
    }
    if (!nullToAbsent || uzivatelIc != null) {
      map['uzivatel_ic'] = Variable<String>(uzivatelIc);
    }
    if (!nullToAbsent || uzivatelDic != null) {
      map['uzivatel_dic'] = Variable<String>(uzivatelDic);
    }
    if (!nullToAbsent || uzivatelTelefon != null) {
      map['uzivatel_telefon'] = Variable<String>(uzivatelTelefon);
    }
    if (!nullToAbsent || uzivatelEmail != null) {
      map['uzivatel_email'] = Variable<String>(uzivatelEmail);
    }
    if (!nullToAbsent || okres != null) {
      map['okres'] = Variable<String>(okres);
    }
    if (!nullToAbsent || barva != null) {
      map['barva'] = Variable<int>(barva);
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
      uzivatelNazev: uzivatelNazev == null && nullToAbsent
          ? const Value.absent()
          : Value(uzivatelNazev),
      uzivatelAdresa: uzivatelAdresa == null && nullToAbsent
          ? const Value.absent()
          : Value(uzivatelAdresa),
      uzivatelPsc: uzivatelPsc == null && nullToAbsent
          ? const Value.absent()
          : Value(uzivatelPsc),
      uzivatelIc: uzivatelIc == null && nullToAbsent
          ? const Value.absent()
          : Value(uzivatelIc),
      uzivatelDic: uzivatelDic == null && nullToAbsent
          ? const Value.absent()
          : Value(uzivatelDic),
      uzivatelTelefon: uzivatelTelefon == null && nullToAbsent
          ? const Value.absent()
          : Value(uzivatelTelefon),
      uzivatelEmail: uzivatelEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(uzivatelEmail),
      okres: okres == null && nullToAbsent
          ? const Value.absent()
          : Value(okres),
      barva: barva == null && nullToAbsent
          ? const Value.absent()
          : Value(barva),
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
      uzivatelNazev: serializer.fromJson<String?>(json['uzivatelNazev']),
      uzivatelAdresa: serializer.fromJson<String?>(json['uzivatelAdresa']),
      uzivatelPsc: serializer.fromJson<String?>(json['uzivatelPsc']),
      uzivatelIc: serializer.fromJson<String?>(json['uzivatelIc']),
      uzivatelDic: serializer.fromJson<String?>(json['uzivatelDic']),
      uzivatelTelefon: serializer.fromJson<String?>(json['uzivatelTelefon']),
      uzivatelEmail: serializer.fromJson<String?>(json['uzivatelEmail']),
      okres: serializer.fromJson<String?>(json['okres']),
      barva: serializer.fromJson<int?>(json['barva']),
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
      'uzivatelNazev': serializer.toJson<String?>(uzivatelNazev),
      'uzivatelAdresa': serializer.toJson<String?>(uzivatelAdresa),
      'uzivatelPsc': serializer.toJson<String?>(uzivatelPsc),
      'uzivatelIc': serializer.toJson<String?>(uzivatelIc),
      'uzivatelDic': serializer.toJson<String?>(uzivatelDic),
      'uzivatelTelefon': serializer.toJson<String?>(uzivatelTelefon),
      'uzivatelEmail': serializer.toJson<String?>(uzivatelEmail),
      'okres': serializer.toJson<String?>(okres),
      'barva': serializer.toJson<int?>(barva),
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
    Value<String?> uzivatelNazev = const Value.absent(),
    Value<String?> uzivatelAdresa = const Value.absent(),
    Value<String?> uzivatelPsc = const Value.absent(),
    Value<String?> uzivatelIc = const Value.absent(),
    Value<String?> uzivatelDic = const Value.absent(),
    Value<String?> uzivatelTelefon = const Value.absent(),
    Value<String?> uzivatelEmail = const Value.absent(),
    Value<String?> okres = const Value.absent(),
    Value<int?> barva = const Value.absent(),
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
    uzivatelNazev: uzivatelNazev.present
        ? uzivatelNazev.value
        : this.uzivatelNazev,
    uzivatelAdresa: uzivatelAdresa.present
        ? uzivatelAdresa.value
        : this.uzivatelAdresa,
    uzivatelPsc: uzivatelPsc.present ? uzivatelPsc.value : this.uzivatelPsc,
    uzivatelIc: uzivatelIc.present ? uzivatelIc.value : this.uzivatelIc,
    uzivatelDic: uzivatelDic.present ? uzivatelDic.value : this.uzivatelDic,
    uzivatelTelefon: uzivatelTelefon.present
        ? uzivatelTelefon.value
        : this.uzivatelTelefon,
    uzivatelEmail: uzivatelEmail.present
        ? uzivatelEmail.value
        : this.uzivatelEmail,
    okres: okres.present ? okres.value : this.okres,
    barva: barva.present ? barva.value : this.barva,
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
      uzivatelNazev: data.uzivatelNazev.present
          ? data.uzivatelNazev.value
          : this.uzivatelNazev,
      uzivatelAdresa: data.uzivatelAdresa.present
          ? data.uzivatelAdresa.value
          : this.uzivatelAdresa,
      uzivatelPsc: data.uzivatelPsc.present
          ? data.uzivatelPsc.value
          : this.uzivatelPsc,
      uzivatelIc: data.uzivatelIc.present
          ? data.uzivatelIc.value
          : this.uzivatelIc,
      uzivatelDic: data.uzivatelDic.present
          ? data.uzivatelDic.value
          : this.uzivatelDic,
      uzivatelTelefon: data.uzivatelTelefon.present
          ? data.uzivatelTelefon.value
          : this.uzivatelTelefon,
      uzivatelEmail: data.uzivatelEmail.present
          ? data.uzivatelEmail.value
          : this.uzivatelEmail,
      okres: data.okres.present ? data.okres.value : this.okres,
      barva: data.barva.present ? data.barva.value : this.barva,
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
          ..write('poznamka: $poznamka, ')
          ..write('uzivatelNazev: $uzivatelNazev, ')
          ..write('uzivatelAdresa: $uzivatelAdresa, ')
          ..write('uzivatelPsc: $uzivatelPsc, ')
          ..write('uzivatelIc: $uzivatelIc, ')
          ..write('uzivatelDic: $uzivatelDic, ')
          ..write('uzivatelTelefon: $uzivatelTelefon, ')
          ..write('uzivatelEmail: $uzivatelEmail, ')
          ..write('okres: $okres, ')
          ..write('barva: $barva')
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
    uzivatelNazev,
    uzivatelAdresa,
    uzivatelPsc,
    uzivatelIc,
    uzivatelDic,
    uzivatelTelefon,
    uzivatelEmail,
    okres,
    barva,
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
          other.poznamka == this.poznamka &&
          other.uzivatelNazev == this.uzivatelNazev &&
          other.uzivatelAdresa == this.uzivatelAdresa &&
          other.uzivatelPsc == this.uzivatelPsc &&
          other.uzivatelIc == this.uzivatelIc &&
          other.uzivatelDic == this.uzivatelDic &&
          other.uzivatelTelefon == this.uzivatelTelefon &&
          other.uzivatelEmail == this.uzivatelEmail &&
          other.okres == this.okres &&
          other.barva == this.barva);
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
  final Value<String?> uzivatelNazev;
  final Value<String?> uzivatelAdresa;
  final Value<String?> uzivatelPsc;
  final Value<String?> uzivatelIc;
  final Value<String?> uzivatelDic;
  final Value<String?> uzivatelTelefon;
  final Value<String?> uzivatelEmail;
  final Value<String?> okres;
  final Value<int?> barva;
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
    this.uzivatelNazev = const Value.absent(),
    this.uzivatelAdresa = const Value.absent(),
    this.uzivatelPsc = const Value.absent(),
    this.uzivatelIc = const Value.absent(),
    this.uzivatelDic = const Value.absent(),
    this.uzivatelTelefon = const Value.absent(),
    this.uzivatelEmail = const Value.absent(),
    this.okres = const Value.absent(),
    this.barva = const Value.absent(),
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
    this.uzivatelNazev = const Value.absent(),
    this.uzivatelAdresa = const Value.absent(),
    this.uzivatelPsc = const Value.absent(),
    this.uzivatelIc = const Value.absent(),
    this.uzivatelDic = const Value.absent(),
    this.uzivatelTelefon = const Value.absent(),
    this.uzivatelEmail = const Value.absent(),
    this.okres = const Value.absent(),
    this.barva = const Value.absent(),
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
    Expression<String>? uzivatelNazev,
    Expression<String>? uzivatelAdresa,
    Expression<String>? uzivatelPsc,
    Expression<String>? uzivatelIc,
    Expression<String>? uzivatelDic,
    Expression<String>? uzivatelTelefon,
    Expression<String>? uzivatelEmail,
    Expression<String>? okres,
    Expression<int>? barva,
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
      if (uzivatelNazev != null) 'uzivatel_nazev': uzivatelNazev,
      if (uzivatelAdresa != null) 'uzivatel_adresa': uzivatelAdresa,
      if (uzivatelPsc != null) 'uzivatel_psc': uzivatelPsc,
      if (uzivatelIc != null) 'uzivatel_ic': uzivatelIc,
      if (uzivatelDic != null) 'uzivatel_dic': uzivatelDic,
      if (uzivatelTelefon != null) 'uzivatel_telefon': uzivatelTelefon,
      if (uzivatelEmail != null) 'uzivatel_email': uzivatelEmail,
      if (okres != null) 'okres': okres,
      if (barva != null) 'barva': barva,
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
    Value<String?>? uzivatelNazev,
    Value<String?>? uzivatelAdresa,
    Value<String?>? uzivatelPsc,
    Value<String?>? uzivatelIc,
    Value<String?>? uzivatelDic,
    Value<String?>? uzivatelTelefon,
    Value<String?>? uzivatelEmail,
    Value<String?>? okres,
    Value<int?>? barva,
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
      uzivatelNazev: uzivatelNazev ?? this.uzivatelNazev,
      uzivatelAdresa: uzivatelAdresa ?? this.uzivatelAdresa,
      uzivatelPsc: uzivatelPsc ?? this.uzivatelPsc,
      uzivatelIc: uzivatelIc ?? this.uzivatelIc,
      uzivatelDic: uzivatelDic ?? this.uzivatelDic,
      uzivatelTelefon: uzivatelTelefon ?? this.uzivatelTelefon,
      uzivatelEmail: uzivatelEmail ?? this.uzivatelEmail,
      okres: okres ?? this.okres,
      barva: barva ?? this.barva,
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
    if (uzivatelNazev.present) {
      map['uzivatel_nazev'] = Variable<String>(uzivatelNazev.value);
    }
    if (uzivatelAdresa.present) {
      map['uzivatel_adresa'] = Variable<String>(uzivatelAdresa.value);
    }
    if (uzivatelPsc.present) {
      map['uzivatel_psc'] = Variable<String>(uzivatelPsc.value);
    }
    if (uzivatelIc.present) {
      map['uzivatel_ic'] = Variable<String>(uzivatelIc.value);
    }
    if (uzivatelDic.present) {
      map['uzivatel_dic'] = Variable<String>(uzivatelDic.value);
    }
    if (uzivatelTelefon.present) {
      map['uzivatel_telefon'] = Variable<String>(uzivatelTelefon.value);
    }
    if (uzivatelEmail.present) {
      map['uzivatel_email'] = Variable<String>(uzivatelEmail.value);
    }
    if (okres.present) {
      map['okres'] = Variable<String>(okres.value);
    }
    if (barva.present) {
      map['barva'] = Variable<int>(barva.value);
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
          ..write('poznamka: $poznamka, ')
          ..write('uzivatelNazev: $uzivatelNazev, ')
          ..write('uzivatelAdresa: $uzivatelAdresa, ')
          ..write('uzivatelPsc: $uzivatelPsc, ')
          ..write('uzivatelIc: $uzivatelIc, ')
          ..write('uzivatelDic: $uzivatelDic, ')
          ..write('uzivatelTelefon: $uzivatelTelefon, ')
          ..write('uzivatelEmail: $uzivatelEmail, ')
          ..write('okres: $okres, ')
          ..write('barva: $barva')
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

class $PlombyTable extends Plomby with TableInfo<$PlombyTable, Plomba> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlombyTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _serieMeta = const VerificationMeta('serie');
  @override
  late final GeneratedColumn<String> serie = GeneratedColumn<String>(
    'serie',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cisloMeta = const VerificationMeta('cislo');
  @override
  late final GeneratedColumn<String> cislo = GeneratedColumn<String>(
    'cislo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rokMeta = const VerificationMeta('rok');
  @override
  late final GeneratedColumn<int> rok = GeneratedColumn<int>(
    'rok',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _druhMeta = const VerificationMeta('druh');
  @override
  late final GeneratedColumn<String> druh = GeneratedColumn<String>(
    'druh',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StavPlomby, String> stav =
      GeneratedColumn<String>(
        'stav',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(StavPlomby.volna.name),
      ).withConverter<StavPlomby>($PlombyTable.$converterstav);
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
    serie,
    cislo,
    rok,
    druh,
    stav,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plomby';
  @override
  VerificationContext validateIntegrity(
    Insertable<Plomba> instance, {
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
    if (data.containsKey('serie')) {
      context.handle(
        _serieMeta,
        serie.isAcceptableOrUnknown(data['serie']!, _serieMeta),
      );
    }
    if (data.containsKey('cislo')) {
      context.handle(
        _cisloMeta,
        cislo.isAcceptableOrUnknown(data['cislo']!, _cisloMeta),
      );
    } else if (isInserting) {
      context.missing(_cisloMeta);
    }
    if (data.containsKey('rok')) {
      context.handle(
        _rokMeta,
        rok.isAcceptableOrUnknown(data['rok']!, _rokMeta),
      );
    } else if (isInserting) {
      context.missing(_rokMeta);
    }
    if (data.containsKey('druh')) {
      context.handle(
        _druhMeta,
        druh.isAcceptableOrUnknown(data['druh']!, _druhMeta),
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
  Plomba map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Plomba(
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
      serie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serie'],
      ),
      cislo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cislo'],
      )!,
      rok: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rok'],
      )!,
      druh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}druh'],
      ),
      stav: $PlombyTable.$converterstav.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stav'],
        )!,
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $PlombyTable createAlias(String alias) {
    return $PlombyTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StavPlomby, String, String> $converterstav =
      const EnumNameConverter<StavPlomby>(StavPlomby.values);
}

class Plomba extends DataClass implements Insertable<Plomba> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final String? serie;
  final String cislo;
  final int rok;

  /// Pro jaký druh plomba je (když je to na plombě nebo ve výdejce uvedeno).
  final String? druh;
  final StavPlomby stav;
  final String? poznamka;
  const Plomba({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    this.serie,
    required this.cislo,
    required this.rok,
    this.druh,
    required this.stav,
    this.poznamka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || serie != null) {
      map['serie'] = Variable<String>(serie);
    }
    map['cislo'] = Variable<String>(cislo);
    map['rok'] = Variable<int>(rok);
    if (!nullToAbsent || druh != null) {
      map['druh'] = Variable<String>(druh);
    }
    {
      map['stav'] = Variable<String>($PlombyTable.$converterstav.toSql(stav));
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  PlombyCompanion toCompanion(bool nullToAbsent) {
    return PlombyCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      serie: serie == null && nullToAbsent
          ? const Value.absent()
          : Value(serie),
      cislo: Value(cislo),
      rok: Value(rok),
      druh: druh == null && nullToAbsent ? const Value.absent() : Value(druh),
      stav: Value(stav),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Plomba.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Plomba(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      serie: serializer.fromJson<String?>(json['serie']),
      cislo: serializer.fromJson<String>(json['cislo']),
      rok: serializer.fromJson<int>(json['rok']),
      druh: serializer.fromJson<String?>(json['druh']),
      stav: $PlombyTable.$converterstav.fromJson(
        serializer.fromJson<String>(json['stav']),
      ),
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
      'serie': serializer.toJson<String?>(serie),
      'cislo': serializer.toJson<String>(cislo),
      'rok': serializer.toJson<int>(rok),
      'druh': serializer.toJson<String?>(druh),
      'stav': serializer.toJson<String>(
        $PlombyTable.$converterstav.toJson(stav),
      ),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Plomba copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    Value<String?> serie = const Value.absent(),
    String? cislo,
    int? rok,
    Value<String?> druh = const Value.absent(),
    StavPlomby? stav,
    Value<String?> poznamka = const Value.absent(),
  }) => Plomba(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    serie: serie.present ? serie.value : this.serie,
    cislo: cislo ?? this.cislo,
    rok: rok ?? this.rok,
    druh: druh.present ? druh.value : this.druh,
    stav: stav ?? this.stav,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Plomba copyWithCompanion(PlombyCompanion data) {
    return Plomba(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      serie: data.serie.present ? data.serie.value : this.serie,
      cislo: data.cislo.present ? data.cislo.value : this.cislo,
      rok: data.rok.present ? data.rok.value : this.rok,
      druh: data.druh.present ? data.druh.value : this.druh,
      stav: data.stav.present ? data.stav.value : this.stav,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Plomba(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('serie: $serie, ')
          ..write('cislo: $cislo, ')
          ..write('rok: $rok, ')
          ..write('druh: $druh, ')
          ..write('stav: $stav, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    serie,
    cislo,
    rok,
    druh,
    stav,
    poznamka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Plomba &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.serie == this.serie &&
          other.cislo == this.cislo &&
          other.rok == this.rok &&
          other.druh == this.druh &&
          other.stav == this.stav &&
          other.poznamka == this.poznamka);
}

class PlombyCompanion extends UpdateCompanion<Plomba> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<String?> serie;
  final Value<String> cislo;
  final Value<int> rok;
  final Value<String?> druh;
  final Value<StavPlomby> stav;
  final Value<String?> poznamka;
  const PlombyCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.serie = const Value.absent(),
    this.cislo = const Value.absent(),
    this.rok = const Value.absent(),
    this.druh = const Value.absent(),
    this.stav = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  PlombyCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.serie = const Value.absent(),
    required String cislo,
    required int rok,
    this.druh = const Value.absent(),
    this.stav = const Value.absent(),
    this.poznamka = const Value.absent(),
  }) : cislo = Value(cislo),
       rok = Value(rok);
  static Insertable<Plomba> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<String>? serie,
    Expression<String>? cislo,
    Expression<int>? rok,
    Expression<String>? druh,
    Expression<String>? stav,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (serie != null) 'serie': serie,
      if (cislo != null) 'cislo': cislo,
      if (rok != null) 'rok': rok,
      if (druh != null) 'druh': druh,
      if (stav != null) 'stav': stav,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  PlombyCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<String?>? serie,
    Value<String>? cislo,
    Value<int>? rok,
    Value<String?>? druh,
    Value<StavPlomby>? stav,
    Value<String?>? poznamka,
  }) {
    return PlombyCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      serie: serie ?? this.serie,
      cislo: cislo ?? this.cislo,
      rok: rok ?? this.rok,
      druh: druh ?? this.druh,
      stav: stav ?? this.stav,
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
    if (serie.present) {
      map['serie'] = Variable<String>(serie.value);
    }
    if (cislo.present) {
      map['cislo'] = Variable<String>(cislo.value);
    }
    if (rok.present) {
      map['rok'] = Variable<int>(rok.value);
    }
    if (druh.present) {
      map['druh'] = Variable<String>(druh.value);
    }
    if (stav.present) {
      map['stav'] = Variable<String>(
        $PlombyTable.$converterstav.toSql(stav.value),
      );
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlombyCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('serie: $serie, ')
          ..write('cislo: $cislo, ')
          ..write('rok: $rok, ')
          ..write('druh: $druh, ')
          ..write('stav: $stav, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }
}

class $UlovkyTable extends Ulovky with TableInfo<$UlovkyTable, Ulovek> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UlovkyTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _datumMeta = const VerificationMeta('datum');
  @override
  late final GeneratedColumn<DateTime> datum = GeneratedColumn<DateTime>(
    'datum',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _druhMeta = const VerificationMeta('druh');
  @override
  late final GeneratedColumn<String> druh = GeneratedColumn<String>(
    'druh',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategorieMeta = const VerificationMeta(
    'kategorie',
  );
  @override
  late final GeneratedColumn<String> kategorie = GeneratedColumn<String>(
    'kategorie',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Pohlavi, String> pohlavi =
      GeneratedColumn<String>(
        'pohlavi',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(Pohlavi.neurceno.name),
      ).withConverter<Pohlavi>($UlovkyTable.$converterpohlavi);
  static const VerificationMeta _vekovaTridaMeta = const VerificationMeta(
    'vekovaTrida',
  );
  @override
  late final GeneratedColumn<int> vekovaTrida = GeneratedColumn<int>(
    'vekova_trida',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ZpusobUlovku, String> zpusob =
      GeneratedColumn<String>(
        'zpusob',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ZpusobUlovku.individualni.name),
      ).withConverter<ZpusobUlovku>($UlovkyTable.$converterzpusob);
  static const VerificationMeta _hmotnostKgMeta = const VerificationMeta(
    'hmotnostKg',
  );
  @override
  late final GeneratedColumn<double> hmotnostKg = GeneratedColumn<double>(
    'hmotnost_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plombaIdMeta = const VerificationMeta(
    'plombaId',
  );
  @override
  late final GeneratedColumn<int> plombaId = GeneratedColumn<int>(
    'plomba_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plomby (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _lovecMeta = const VerificationMeta('lovec');
  @override
  late final GeneratedColumn<String> lovec = GeneratedColumn<String>(
    'lovec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cisloPovolenkyMeta = const VerificationMeta(
    'cisloPovolenky',
  );
  @override
  late final GeneratedColumn<String> cisloPovolenky = GeneratedColumn<String>(
    'cislo_povolenky',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prohlidkaDatumMeta = const VerificationMeta(
    'prohlidkaDatum',
  );
  @override
  late final GeneratedColumn<DateTime> prohlidkaDatum =
      GeneratedColumn<DateTime>(
        'prohlidka_datum',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _proskolenaOsobaMeta = const VerificationMeta(
    'proskolenaOsoba',
  );
  @override
  late final GeneratedColumn<String> proskolenaOsoba = GeneratedColumn<String>(
    'proskolena_osoba',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proskolenaOsobaCisloMeta =
      const VerificationMeta('proskolenaOsobaCislo');
  @override
  late final GeneratedColumn<String> proskolenaOsobaCislo =
      GeneratedColumn<String>(
        'proskolena_osoba_cislo',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _rizikoMeta = const VerificationMeta('riziko');
  @override
  late final GeneratedColumn<bool> riziko = GeneratedColumn<bool>(
    'riziko',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("riziko" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    datum,
    druh,
    kategorie,
    pohlavi,
    vekovaTrida,
    zpusob,
    hmotnostKg,
    lat,
    lon,
    plombaId,
    lovec,
    cisloPovolenky,
    prohlidkaDatum,
    proskolenaOsoba,
    proskolenaOsobaCislo,
    riziko,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ulovky';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ulovek> instance, {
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
    if (data.containsKey('datum')) {
      context.handle(
        _datumMeta,
        datum.isAcceptableOrUnknown(data['datum']!, _datumMeta),
      );
    } else if (isInserting) {
      context.missing(_datumMeta);
    }
    if (data.containsKey('druh')) {
      context.handle(
        _druhMeta,
        druh.isAcceptableOrUnknown(data['druh']!, _druhMeta),
      );
    } else if (isInserting) {
      context.missing(_druhMeta);
    }
    if (data.containsKey('kategorie')) {
      context.handle(
        _kategorieMeta,
        kategorie.isAcceptableOrUnknown(data['kategorie']!, _kategorieMeta),
      );
    }
    if (data.containsKey('vekova_trida')) {
      context.handle(
        _vekovaTridaMeta,
        vekovaTrida.isAcceptableOrUnknown(
          data['vekova_trida']!,
          _vekovaTridaMeta,
        ),
      );
    }
    if (data.containsKey('hmotnost_kg')) {
      context.handle(
        _hmotnostKgMeta,
        hmotnostKg.isAcceptableOrUnknown(data['hmotnost_kg']!, _hmotnostKgMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    }
    if (data.containsKey('plomba_id')) {
      context.handle(
        _plombaIdMeta,
        plombaId.isAcceptableOrUnknown(data['plomba_id']!, _plombaIdMeta),
      );
    }
    if (data.containsKey('lovec')) {
      context.handle(
        _lovecMeta,
        lovec.isAcceptableOrUnknown(data['lovec']!, _lovecMeta),
      );
    }
    if (data.containsKey('cislo_povolenky')) {
      context.handle(
        _cisloPovolenkyMeta,
        cisloPovolenky.isAcceptableOrUnknown(
          data['cislo_povolenky']!,
          _cisloPovolenkyMeta,
        ),
      );
    }
    if (data.containsKey('prohlidka_datum')) {
      context.handle(
        _prohlidkaDatumMeta,
        prohlidkaDatum.isAcceptableOrUnknown(
          data['prohlidka_datum']!,
          _prohlidkaDatumMeta,
        ),
      );
    }
    if (data.containsKey('proskolena_osoba')) {
      context.handle(
        _proskolenaOsobaMeta,
        proskolenaOsoba.isAcceptableOrUnknown(
          data['proskolena_osoba']!,
          _proskolenaOsobaMeta,
        ),
      );
    }
    if (data.containsKey('proskolena_osoba_cislo')) {
      context.handle(
        _proskolenaOsobaCisloMeta,
        proskolenaOsobaCislo.isAcceptableOrUnknown(
          data['proskolena_osoba_cislo']!,
          _proskolenaOsobaCisloMeta,
        ),
      );
    }
    if (data.containsKey('riziko')) {
      context.handle(
        _rizikoMeta,
        riziko.isAcceptableOrUnknown(data['riziko']!, _rizikoMeta),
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
  Ulovek map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ulovek(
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
      datum: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}datum'],
      )!,
      druh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}druh'],
      )!,
      kategorie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategorie'],
      ),
      pohlavi: $UlovkyTable.$converterpohlavi.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}pohlavi'],
        )!,
      ),
      vekovaTrida: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vekova_trida'],
      ),
      zpusob: $UlovkyTable.$converterzpusob.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}zpusob'],
        )!,
      ),
      hmotnostKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hmotnost_kg'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      ),
      plombaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plomba_id'],
      ),
      lovec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lovec'],
      ),
      cisloPovolenky: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cislo_povolenky'],
      ),
      prohlidkaDatum: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}prohlidka_datum'],
      ),
      proskolenaOsoba: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proskolena_osoba'],
      ),
      proskolenaOsobaCislo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proskolena_osoba_cislo'],
      ),
      riziko: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}riziko'],
      )!,
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $UlovkyTable createAlias(String alias) {
    return $UlovkyTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Pohlavi, String, String> $converterpohlavi =
      const EnumNameConverter<Pohlavi>(Pohlavi.values);
  static JsonTypeConverter2<ZpusobUlovku, String, String> $converterzpusob =
      const EnumNameConverter<ZpusobUlovku>(ZpusobUlovku.values);
}

class Ulovek extends DataClass implements Insertable<Ulovek> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final int? honitbaId;
  final DateTime datum;
  final String druh;
  final String? kategorie;
  final Pohlavi pohlavi;

  /// Věková třída samce spárkaté zvěře, 1 až 3 (od verze schématu 5).
  final int? vekovaTrida;
  final ZpusobUlovku zpusob;

  /// Hmotnost vyvrženého kusu v kg.
  final double? hmotnostKg;
  final double? lat;
  final double? lon;
  final int? plombaId;
  final String? lovec;
  final String? cisloPovolenky;
  final DateTime? prohlidkaDatum;
  final String? proskolenaOsoba;
  final String? proskolenaOsobaCislo;
  final bool riziko;
  final String? poznamka;
  const Ulovek({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    this.honitbaId,
    required this.datum,
    required this.druh,
    this.kategorie,
    required this.pohlavi,
    this.vekovaTrida,
    required this.zpusob,
    this.hmotnostKg,
    this.lat,
    this.lon,
    this.plombaId,
    this.lovec,
    this.cisloPovolenky,
    this.prohlidkaDatum,
    this.proskolenaOsoba,
    this.proskolenaOsobaCislo,
    required this.riziko,
    this.poznamka,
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
    map['datum'] = Variable<DateTime>(datum);
    map['druh'] = Variable<String>(druh);
    if (!nullToAbsent || kategorie != null) {
      map['kategorie'] = Variable<String>(kategorie);
    }
    {
      map['pohlavi'] = Variable<String>(
        $UlovkyTable.$converterpohlavi.toSql(pohlavi),
      );
    }
    if (!nullToAbsent || vekovaTrida != null) {
      map['vekova_trida'] = Variable<int>(vekovaTrida);
    }
    {
      map['zpusob'] = Variable<String>(
        $UlovkyTable.$converterzpusob.toSql(zpusob),
      );
    }
    if (!nullToAbsent || hmotnostKg != null) {
      map['hmotnost_kg'] = Variable<double>(hmotnostKg);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lon != null) {
      map['lon'] = Variable<double>(lon);
    }
    if (!nullToAbsent || plombaId != null) {
      map['plomba_id'] = Variable<int>(plombaId);
    }
    if (!nullToAbsent || lovec != null) {
      map['lovec'] = Variable<String>(lovec);
    }
    if (!nullToAbsent || cisloPovolenky != null) {
      map['cislo_povolenky'] = Variable<String>(cisloPovolenky);
    }
    if (!nullToAbsent || prohlidkaDatum != null) {
      map['prohlidka_datum'] = Variable<DateTime>(prohlidkaDatum);
    }
    if (!nullToAbsent || proskolenaOsoba != null) {
      map['proskolena_osoba'] = Variable<String>(proskolenaOsoba);
    }
    if (!nullToAbsent || proskolenaOsobaCislo != null) {
      map['proskolena_osoba_cislo'] = Variable<String>(proskolenaOsobaCislo);
    }
    map['riziko'] = Variable<bool>(riziko);
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  UlovkyCompanion toCompanion(bool nullToAbsent) {
    return UlovkyCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      honitbaId: honitbaId == null && nullToAbsent
          ? const Value.absent()
          : Value(honitbaId),
      datum: Value(datum),
      druh: Value(druh),
      kategorie: kategorie == null && nullToAbsent
          ? const Value.absent()
          : Value(kategorie),
      pohlavi: Value(pohlavi),
      vekovaTrida: vekovaTrida == null && nullToAbsent
          ? const Value.absent()
          : Value(vekovaTrida),
      zpusob: Value(zpusob),
      hmotnostKg: hmotnostKg == null && nullToAbsent
          ? const Value.absent()
          : Value(hmotnostKg),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      plombaId: plombaId == null && nullToAbsent
          ? const Value.absent()
          : Value(plombaId),
      lovec: lovec == null && nullToAbsent
          ? const Value.absent()
          : Value(lovec),
      cisloPovolenky: cisloPovolenky == null && nullToAbsent
          ? const Value.absent()
          : Value(cisloPovolenky),
      prohlidkaDatum: prohlidkaDatum == null && nullToAbsent
          ? const Value.absent()
          : Value(prohlidkaDatum),
      proskolenaOsoba: proskolenaOsoba == null && nullToAbsent
          ? const Value.absent()
          : Value(proskolenaOsoba),
      proskolenaOsobaCislo: proskolenaOsobaCislo == null && nullToAbsent
          ? const Value.absent()
          : Value(proskolenaOsobaCislo),
      riziko: Value(riziko),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Ulovek.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ulovek(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      honitbaId: serializer.fromJson<int?>(json['honitbaId']),
      datum: serializer.fromJson<DateTime>(json['datum']),
      druh: serializer.fromJson<String>(json['druh']),
      kategorie: serializer.fromJson<String?>(json['kategorie']),
      pohlavi: $UlovkyTable.$converterpohlavi.fromJson(
        serializer.fromJson<String>(json['pohlavi']),
      ),
      vekovaTrida: serializer.fromJson<int?>(json['vekovaTrida']),
      zpusob: $UlovkyTable.$converterzpusob.fromJson(
        serializer.fromJson<String>(json['zpusob']),
      ),
      hmotnostKg: serializer.fromJson<double?>(json['hmotnostKg']),
      lat: serializer.fromJson<double?>(json['lat']),
      lon: serializer.fromJson<double?>(json['lon']),
      plombaId: serializer.fromJson<int?>(json['plombaId']),
      lovec: serializer.fromJson<String?>(json['lovec']),
      cisloPovolenky: serializer.fromJson<String?>(json['cisloPovolenky']),
      prohlidkaDatum: serializer.fromJson<DateTime?>(json['prohlidkaDatum']),
      proskolenaOsoba: serializer.fromJson<String?>(json['proskolenaOsoba']),
      proskolenaOsobaCislo: serializer.fromJson<String?>(
        json['proskolenaOsobaCislo'],
      ),
      riziko: serializer.fromJson<bool>(json['riziko']),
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
      'honitbaId': serializer.toJson<int?>(honitbaId),
      'datum': serializer.toJson<DateTime>(datum),
      'druh': serializer.toJson<String>(druh),
      'kategorie': serializer.toJson<String?>(kategorie),
      'pohlavi': serializer.toJson<String>(
        $UlovkyTable.$converterpohlavi.toJson(pohlavi),
      ),
      'vekovaTrida': serializer.toJson<int?>(vekovaTrida),
      'zpusob': serializer.toJson<String>(
        $UlovkyTable.$converterzpusob.toJson(zpusob),
      ),
      'hmotnostKg': serializer.toJson<double?>(hmotnostKg),
      'lat': serializer.toJson<double?>(lat),
      'lon': serializer.toJson<double?>(lon),
      'plombaId': serializer.toJson<int?>(plombaId),
      'lovec': serializer.toJson<String?>(lovec),
      'cisloPovolenky': serializer.toJson<String?>(cisloPovolenky),
      'prohlidkaDatum': serializer.toJson<DateTime?>(prohlidkaDatum),
      'proskolenaOsoba': serializer.toJson<String?>(proskolenaOsoba),
      'proskolenaOsobaCislo': serializer.toJson<String?>(proskolenaOsobaCislo),
      'riziko': serializer.toJson<bool>(riziko),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Ulovek copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    Value<int?> honitbaId = const Value.absent(),
    DateTime? datum,
    String? druh,
    Value<String?> kategorie = const Value.absent(),
    Pohlavi? pohlavi,
    Value<int?> vekovaTrida = const Value.absent(),
    ZpusobUlovku? zpusob,
    Value<double?> hmotnostKg = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lon = const Value.absent(),
    Value<int?> plombaId = const Value.absent(),
    Value<String?> lovec = const Value.absent(),
    Value<String?> cisloPovolenky = const Value.absent(),
    Value<DateTime?> prohlidkaDatum = const Value.absent(),
    Value<String?> proskolenaOsoba = const Value.absent(),
    Value<String?> proskolenaOsobaCislo = const Value.absent(),
    bool? riziko,
    Value<String?> poznamka = const Value.absent(),
  }) => Ulovek(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    honitbaId: honitbaId.present ? honitbaId.value : this.honitbaId,
    datum: datum ?? this.datum,
    druh: druh ?? this.druh,
    kategorie: kategorie.present ? kategorie.value : this.kategorie,
    pohlavi: pohlavi ?? this.pohlavi,
    vekovaTrida: vekovaTrida.present ? vekovaTrida.value : this.vekovaTrida,
    zpusob: zpusob ?? this.zpusob,
    hmotnostKg: hmotnostKg.present ? hmotnostKg.value : this.hmotnostKg,
    lat: lat.present ? lat.value : this.lat,
    lon: lon.present ? lon.value : this.lon,
    plombaId: plombaId.present ? plombaId.value : this.plombaId,
    lovec: lovec.present ? lovec.value : this.lovec,
    cisloPovolenky: cisloPovolenky.present
        ? cisloPovolenky.value
        : this.cisloPovolenky,
    prohlidkaDatum: prohlidkaDatum.present
        ? prohlidkaDatum.value
        : this.prohlidkaDatum,
    proskolenaOsoba: proskolenaOsoba.present
        ? proskolenaOsoba.value
        : this.proskolenaOsoba,
    proskolenaOsobaCislo: proskolenaOsobaCislo.present
        ? proskolenaOsobaCislo.value
        : this.proskolenaOsobaCislo,
    riziko: riziko ?? this.riziko,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Ulovek copyWithCompanion(UlovkyCompanion data) {
    return Ulovek(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      honitbaId: data.honitbaId.present ? data.honitbaId.value : this.honitbaId,
      datum: data.datum.present ? data.datum.value : this.datum,
      druh: data.druh.present ? data.druh.value : this.druh,
      kategorie: data.kategorie.present ? data.kategorie.value : this.kategorie,
      pohlavi: data.pohlavi.present ? data.pohlavi.value : this.pohlavi,
      vekovaTrida: data.vekovaTrida.present
          ? data.vekovaTrida.value
          : this.vekovaTrida,
      zpusob: data.zpusob.present ? data.zpusob.value : this.zpusob,
      hmotnostKg: data.hmotnostKg.present
          ? data.hmotnostKg.value
          : this.hmotnostKg,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      plombaId: data.plombaId.present ? data.plombaId.value : this.plombaId,
      lovec: data.lovec.present ? data.lovec.value : this.lovec,
      cisloPovolenky: data.cisloPovolenky.present
          ? data.cisloPovolenky.value
          : this.cisloPovolenky,
      prohlidkaDatum: data.prohlidkaDatum.present
          ? data.prohlidkaDatum.value
          : this.prohlidkaDatum,
      proskolenaOsoba: data.proskolenaOsoba.present
          ? data.proskolenaOsoba.value
          : this.proskolenaOsoba,
      proskolenaOsobaCislo: data.proskolenaOsobaCislo.present
          ? data.proskolenaOsobaCislo.value
          : this.proskolenaOsobaCislo,
      riziko: data.riziko.present ? data.riziko.value : this.riziko,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ulovek(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaId: $honitbaId, ')
          ..write('datum: $datum, ')
          ..write('druh: $druh, ')
          ..write('kategorie: $kategorie, ')
          ..write('pohlavi: $pohlavi, ')
          ..write('vekovaTrida: $vekovaTrida, ')
          ..write('zpusob: $zpusob, ')
          ..write('hmotnostKg: $hmotnostKg, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('plombaId: $plombaId, ')
          ..write('lovec: $lovec, ')
          ..write('cisloPovolenky: $cisloPovolenky, ')
          ..write('prohlidkaDatum: $prohlidkaDatum, ')
          ..write('proskolenaOsoba: $proskolenaOsoba, ')
          ..write('proskolenaOsobaCislo: $proskolenaOsobaCislo, ')
          ..write('riziko: $riziko, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    vytvoreno,
    zmeneno,
    id,
    honitbaId,
    datum,
    druh,
    kategorie,
    pohlavi,
    vekovaTrida,
    zpusob,
    hmotnostKg,
    lat,
    lon,
    plombaId,
    lovec,
    cisloPovolenky,
    prohlidkaDatum,
    proskolenaOsoba,
    proskolenaOsobaCislo,
    riziko,
    poznamka,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ulovek &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.honitbaId == this.honitbaId &&
          other.datum == this.datum &&
          other.druh == this.druh &&
          other.kategorie == this.kategorie &&
          other.pohlavi == this.pohlavi &&
          other.vekovaTrida == this.vekovaTrida &&
          other.zpusob == this.zpusob &&
          other.hmotnostKg == this.hmotnostKg &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.plombaId == this.plombaId &&
          other.lovec == this.lovec &&
          other.cisloPovolenky == this.cisloPovolenky &&
          other.prohlidkaDatum == this.prohlidkaDatum &&
          other.proskolenaOsoba == this.proskolenaOsoba &&
          other.proskolenaOsobaCislo == this.proskolenaOsobaCislo &&
          other.riziko == this.riziko &&
          other.poznamka == this.poznamka);
}

class UlovkyCompanion extends UpdateCompanion<Ulovek> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<int?> honitbaId;
  final Value<DateTime> datum;
  final Value<String> druh;
  final Value<String?> kategorie;
  final Value<Pohlavi> pohlavi;
  final Value<int?> vekovaTrida;
  final Value<ZpusobUlovku> zpusob;
  final Value<double?> hmotnostKg;
  final Value<double?> lat;
  final Value<double?> lon;
  final Value<int?> plombaId;
  final Value<String?> lovec;
  final Value<String?> cisloPovolenky;
  final Value<DateTime?> prohlidkaDatum;
  final Value<String?> proskolenaOsoba;
  final Value<String?> proskolenaOsobaCislo;
  final Value<bool> riziko;
  final Value<String?> poznamka;
  const UlovkyCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.honitbaId = const Value.absent(),
    this.datum = const Value.absent(),
    this.druh = const Value.absent(),
    this.kategorie = const Value.absent(),
    this.pohlavi = const Value.absent(),
    this.vekovaTrida = const Value.absent(),
    this.zpusob = const Value.absent(),
    this.hmotnostKg = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.plombaId = const Value.absent(),
    this.lovec = const Value.absent(),
    this.cisloPovolenky = const Value.absent(),
    this.prohlidkaDatum = const Value.absent(),
    this.proskolenaOsoba = const Value.absent(),
    this.proskolenaOsobaCislo = const Value.absent(),
    this.riziko = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  UlovkyCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.honitbaId = const Value.absent(),
    required DateTime datum,
    required String druh,
    this.kategorie = const Value.absent(),
    this.pohlavi = const Value.absent(),
    this.vekovaTrida = const Value.absent(),
    this.zpusob = const Value.absent(),
    this.hmotnostKg = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.plombaId = const Value.absent(),
    this.lovec = const Value.absent(),
    this.cisloPovolenky = const Value.absent(),
    this.prohlidkaDatum = const Value.absent(),
    this.proskolenaOsoba = const Value.absent(),
    this.proskolenaOsobaCislo = const Value.absent(),
    this.riziko = const Value.absent(),
    this.poznamka = const Value.absent(),
  }) : datum = Value(datum),
       druh = Value(druh);
  static Insertable<Ulovek> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<int>? honitbaId,
    Expression<DateTime>? datum,
    Expression<String>? druh,
    Expression<String>? kategorie,
    Expression<String>? pohlavi,
    Expression<int>? vekovaTrida,
    Expression<String>? zpusob,
    Expression<double>? hmotnostKg,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<int>? plombaId,
    Expression<String>? lovec,
    Expression<String>? cisloPovolenky,
    Expression<DateTime>? prohlidkaDatum,
    Expression<String>? proskolenaOsoba,
    Expression<String>? proskolenaOsobaCislo,
    Expression<bool>? riziko,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (honitbaId != null) 'honitba_id': honitbaId,
      if (datum != null) 'datum': datum,
      if (druh != null) 'druh': druh,
      if (kategorie != null) 'kategorie': kategorie,
      if (pohlavi != null) 'pohlavi': pohlavi,
      if (vekovaTrida != null) 'vekova_trida': vekovaTrida,
      if (zpusob != null) 'zpusob': zpusob,
      if (hmotnostKg != null) 'hmotnost_kg': hmotnostKg,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (plombaId != null) 'plomba_id': plombaId,
      if (lovec != null) 'lovec': lovec,
      if (cisloPovolenky != null) 'cislo_povolenky': cisloPovolenky,
      if (prohlidkaDatum != null) 'prohlidka_datum': prohlidkaDatum,
      if (proskolenaOsoba != null) 'proskolena_osoba': proskolenaOsoba,
      if (proskolenaOsobaCislo != null)
        'proskolena_osoba_cislo': proskolenaOsobaCislo,
      if (riziko != null) 'riziko': riziko,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  UlovkyCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<int?>? honitbaId,
    Value<DateTime>? datum,
    Value<String>? druh,
    Value<String?>? kategorie,
    Value<Pohlavi>? pohlavi,
    Value<int?>? vekovaTrida,
    Value<ZpusobUlovku>? zpusob,
    Value<double?>? hmotnostKg,
    Value<double?>? lat,
    Value<double?>? lon,
    Value<int?>? plombaId,
    Value<String?>? lovec,
    Value<String?>? cisloPovolenky,
    Value<DateTime?>? prohlidkaDatum,
    Value<String?>? proskolenaOsoba,
    Value<String?>? proskolenaOsobaCislo,
    Value<bool>? riziko,
    Value<String?>? poznamka,
  }) {
    return UlovkyCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      honitbaId: honitbaId ?? this.honitbaId,
      datum: datum ?? this.datum,
      druh: druh ?? this.druh,
      kategorie: kategorie ?? this.kategorie,
      pohlavi: pohlavi ?? this.pohlavi,
      vekovaTrida: vekovaTrida ?? this.vekovaTrida,
      zpusob: zpusob ?? this.zpusob,
      hmotnostKg: hmotnostKg ?? this.hmotnostKg,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      plombaId: plombaId ?? this.plombaId,
      lovec: lovec ?? this.lovec,
      cisloPovolenky: cisloPovolenky ?? this.cisloPovolenky,
      prohlidkaDatum: prohlidkaDatum ?? this.prohlidkaDatum,
      proskolenaOsoba: proskolenaOsoba ?? this.proskolenaOsoba,
      proskolenaOsobaCislo: proskolenaOsobaCislo ?? this.proskolenaOsobaCislo,
      riziko: riziko ?? this.riziko,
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
    if (datum.present) {
      map['datum'] = Variable<DateTime>(datum.value);
    }
    if (druh.present) {
      map['druh'] = Variable<String>(druh.value);
    }
    if (kategorie.present) {
      map['kategorie'] = Variable<String>(kategorie.value);
    }
    if (pohlavi.present) {
      map['pohlavi'] = Variable<String>(
        $UlovkyTable.$converterpohlavi.toSql(pohlavi.value),
      );
    }
    if (vekovaTrida.present) {
      map['vekova_trida'] = Variable<int>(vekovaTrida.value);
    }
    if (zpusob.present) {
      map['zpusob'] = Variable<String>(
        $UlovkyTable.$converterzpusob.toSql(zpusob.value),
      );
    }
    if (hmotnostKg.present) {
      map['hmotnost_kg'] = Variable<double>(hmotnostKg.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (plombaId.present) {
      map['plomba_id'] = Variable<int>(plombaId.value);
    }
    if (lovec.present) {
      map['lovec'] = Variable<String>(lovec.value);
    }
    if (cisloPovolenky.present) {
      map['cislo_povolenky'] = Variable<String>(cisloPovolenky.value);
    }
    if (prohlidkaDatum.present) {
      map['prohlidka_datum'] = Variable<DateTime>(prohlidkaDatum.value);
    }
    if (proskolenaOsoba.present) {
      map['proskolena_osoba'] = Variable<String>(proskolenaOsoba.value);
    }
    if (proskolenaOsobaCislo.present) {
      map['proskolena_osoba_cislo'] = Variable<String>(
        proskolenaOsobaCislo.value,
      );
    }
    if (riziko.present) {
      map['riziko'] = Variable<bool>(riziko.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UlovkyCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaId: $honitbaId, ')
          ..write('datum: $datum, ')
          ..write('druh: $druh, ')
          ..write('kategorie: $kategorie, ')
          ..write('pohlavi: $pohlavi, ')
          ..write('vekovaTrida: $vekovaTrida, ')
          ..write('zpusob: $zpusob, ')
          ..write('hmotnostKg: $hmotnostKg, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('plombaId: $plombaId, ')
          ..write('lovec: $lovec, ')
          ..write('cisloPovolenky: $cisloPovolenky, ')
          ..write('prohlidkaDatum: $prohlidkaDatum, ')
          ..write('proskolenaOsoba: $proskolenaOsoba, ')
          ..write('proskolenaOsobaCislo: $proskolenaOsobaCislo, ')
          ..write('riziko: $riziko, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }
}

class $VysetreniTabulkaTable extends VysetreniTabulka
    with TableInfo<$VysetreniTabulkaTable, Vysetreni> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VysetreniTabulkaTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _ulovekIdMeta = const VerificationMeta(
    'ulovekId',
  );
  @override
  late final GeneratedColumn<int> ulovekId = GeneratedColumn<int>(
    'ulovek_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ulovky (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _odebranoMeta = const VerificationMeta(
    'odebrano',
  );
  @override
  late final GeneratedColumn<DateTime> odebrano = GeneratedColumn<DateTime>(
    'odebrano',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MetodaVysetreni, String> metoda =
      GeneratedColumn<String>(
        'metoda',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(MetodaVysetreni.traviciAkreditovana.name),
      ).withConverter<MetodaVysetreni>($VysetreniTabulkaTable.$convertermetoda);
  static const VerificationMeta _laboratorMeta = const VerificationMeta(
    'laborator',
  );
  @override
  late final GeneratedColumn<String> laborator = GeneratedColumn<String>(
    'laborator',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cisloProtokoluMeta = const VerificationMeta(
    'cisloProtokolu',
  );
  @override
  late final GeneratedColumn<String> cisloProtokolu = GeneratedColumn<String>(
    'cislo_protokolu',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pirkoMeta = const VerificationMeta('pirko');
  @override
  late final GeneratedColumn<bool> pirko = GeneratedColumn<bool>(
    'pirko',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pirko" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  late final GeneratedColumnWithTypeConverter<VysledekVysetreni, String>
  vysledek = GeneratedColumn<String>(
    'vysledek',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(VysledekVysetreni.ceka.name),
  ).withConverter<VysledekVysetreni>($VysetreniTabulkaTable.$convertervysledek);
  static const VerificationMeta _datumVysledkuMeta = const VerificationMeta(
    'datumVysledku',
  );
  @override
  late final GeneratedColumn<DateTime> datumVysledku =
      GeneratedColumn<DateTime>(
        'datum_vysledku',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _protokolSouborMeta = const VerificationMeta(
    'protokolSoubor',
  );
  @override
  late final GeneratedColumn<String> protokolSoubor = GeneratedColumn<String>(
    'protokol_soubor',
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
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    ulovekId,
    odebrano,
    metoda,
    laborator,
    cisloProtokolu,
    pirko,
    vysledek,
    datumVysledku,
    protokolSoubor,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vysetreni';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vysetreni> instance, {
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
    if (data.containsKey('ulovek_id')) {
      context.handle(
        _ulovekIdMeta,
        ulovekId.isAcceptableOrUnknown(data['ulovek_id']!, _ulovekIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ulovekIdMeta);
    }
    if (data.containsKey('odebrano')) {
      context.handle(
        _odebranoMeta,
        odebrano.isAcceptableOrUnknown(data['odebrano']!, _odebranoMeta),
      );
    } else if (isInserting) {
      context.missing(_odebranoMeta);
    }
    if (data.containsKey('laborator')) {
      context.handle(
        _laboratorMeta,
        laborator.isAcceptableOrUnknown(data['laborator']!, _laboratorMeta),
      );
    }
    if (data.containsKey('cislo_protokolu')) {
      context.handle(
        _cisloProtokoluMeta,
        cisloProtokolu.isAcceptableOrUnknown(
          data['cislo_protokolu']!,
          _cisloProtokoluMeta,
        ),
      );
    }
    if (data.containsKey('pirko')) {
      context.handle(
        _pirkoMeta,
        pirko.isAcceptableOrUnknown(data['pirko']!, _pirkoMeta),
      );
    }
    if (data.containsKey('datum_vysledku')) {
      context.handle(
        _datumVysledkuMeta,
        datumVysledku.isAcceptableOrUnknown(
          data['datum_vysledku']!,
          _datumVysledkuMeta,
        ),
      );
    }
    if (data.containsKey('protokol_soubor')) {
      context.handle(
        _protokolSouborMeta,
        protokolSoubor.isAcceptableOrUnknown(
          data['protokol_soubor']!,
          _protokolSouborMeta,
        ),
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
  Vysetreni map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vysetreni(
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
      ulovekId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ulovek_id'],
      )!,
      odebrano: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}odebrano'],
      )!,
      metoda: $VysetreniTabulkaTable.$convertermetoda.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}metoda'],
        )!,
      ),
      laborator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}laborator'],
      ),
      cisloProtokolu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cislo_protokolu'],
      ),
      pirko: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pirko'],
      )!,
      vysledek: $VysetreniTabulkaTable.$convertervysledek.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vysledek'],
        )!,
      ),
      datumVysledku: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}datum_vysledku'],
      ),
      protokolSoubor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protokol_soubor'],
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $VysetreniTabulkaTable createAlias(String alias) {
    return $VysetreniTabulkaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MetodaVysetreni, String, String> $convertermetoda =
      const EnumNameConverter<MetodaVysetreni>(MetodaVysetreni.values);
  static JsonTypeConverter2<VysledekVysetreni, String, String>
  $convertervysledek = const EnumNameConverter<VysledekVysetreni>(
    VysledekVysetreni.values,
  );
}

class Vysetreni extends DataClass implements Insertable<Vysetreni> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final int ulovekId;
  final DateTime odebrano;
  final MetodaVysetreni metoda;
  final String? laborator;
  final String? cisloProtokolu;
  final bool pirko;
  final VysledekVysetreni vysledek;
  final DateTime? datumVysledku;

  /// Cesta k souboru protokolu (PDF nebo fotka) v úložišti aplikace.
  final String? protokolSoubor;
  final String? poznamka;
  const Vysetreni({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.ulovekId,
    required this.odebrano,
    required this.metoda,
    this.laborator,
    this.cisloProtokolu,
    required this.pirko,
    required this.vysledek,
    this.datumVysledku,
    this.protokolSoubor,
    this.poznamka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    map['ulovek_id'] = Variable<int>(ulovekId);
    map['odebrano'] = Variable<DateTime>(odebrano);
    {
      map['metoda'] = Variable<String>(
        $VysetreniTabulkaTable.$convertermetoda.toSql(metoda),
      );
    }
    if (!nullToAbsent || laborator != null) {
      map['laborator'] = Variable<String>(laborator);
    }
    if (!nullToAbsent || cisloProtokolu != null) {
      map['cislo_protokolu'] = Variable<String>(cisloProtokolu);
    }
    map['pirko'] = Variable<bool>(pirko);
    {
      map['vysledek'] = Variable<String>(
        $VysetreniTabulkaTable.$convertervysledek.toSql(vysledek),
      );
    }
    if (!nullToAbsent || datumVysledku != null) {
      map['datum_vysledku'] = Variable<DateTime>(datumVysledku);
    }
    if (!nullToAbsent || protokolSoubor != null) {
      map['protokol_soubor'] = Variable<String>(protokolSoubor);
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  VysetreniTabulkaCompanion toCompanion(bool nullToAbsent) {
    return VysetreniTabulkaCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      ulovekId: Value(ulovekId),
      odebrano: Value(odebrano),
      metoda: Value(metoda),
      laborator: laborator == null && nullToAbsent
          ? const Value.absent()
          : Value(laborator),
      cisloProtokolu: cisloProtokolu == null && nullToAbsent
          ? const Value.absent()
          : Value(cisloProtokolu),
      pirko: Value(pirko),
      vysledek: Value(vysledek),
      datumVysledku: datumVysledku == null && nullToAbsent
          ? const Value.absent()
          : Value(datumVysledku),
      protokolSoubor: protokolSoubor == null && nullToAbsent
          ? const Value.absent()
          : Value(protokolSoubor),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Vysetreni.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vysetreni(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      ulovekId: serializer.fromJson<int>(json['ulovekId']),
      odebrano: serializer.fromJson<DateTime>(json['odebrano']),
      metoda: $VysetreniTabulkaTable.$convertermetoda.fromJson(
        serializer.fromJson<String>(json['metoda']),
      ),
      laborator: serializer.fromJson<String?>(json['laborator']),
      cisloProtokolu: serializer.fromJson<String?>(json['cisloProtokolu']),
      pirko: serializer.fromJson<bool>(json['pirko']),
      vysledek: $VysetreniTabulkaTable.$convertervysledek.fromJson(
        serializer.fromJson<String>(json['vysledek']),
      ),
      datumVysledku: serializer.fromJson<DateTime?>(json['datumVysledku']),
      protokolSoubor: serializer.fromJson<String?>(json['protokolSoubor']),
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
      'ulovekId': serializer.toJson<int>(ulovekId),
      'odebrano': serializer.toJson<DateTime>(odebrano),
      'metoda': serializer.toJson<String>(
        $VysetreniTabulkaTable.$convertermetoda.toJson(metoda),
      ),
      'laborator': serializer.toJson<String?>(laborator),
      'cisloProtokolu': serializer.toJson<String?>(cisloProtokolu),
      'pirko': serializer.toJson<bool>(pirko),
      'vysledek': serializer.toJson<String>(
        $VysetreniTabulkaTable.$convertervysledek.toJson(vysledek),
      ),
      'datumVysledku': serializer.toJson<DateTime?>(datumVysledku),
      'protokolSoubor': serializer.toJson<String?>(protokolSoubor),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Vysetreni copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    int? ulovekId,
    DateTime? odebrano,
    MetodaVysetreni? metoda,
    Value<String?> laborator = const Value.absent(),
    Value<String?> cisloProtokolu = const Value.absent(),
    bool? pirko,
    VysledekVysetreni? vysledek,
    Value<DateTime?> datumVysledku = const Value.absent(),
    Value<String?> protokolSoubor = const Value.absent(),
    Value<String?> poznamka = const Value.absent(),
  }) => Vysetreni(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    ulovekId: ulovekId ?? this.ulovekId,
    odebrano: odebrano ?? this.odebrano,
    metoda: metoda ?? this.metoda,
    laborator: laborator.present ? laborator.value : this.laborator,
    cisloProtokolu: cisloProtokolu.present
        ? cisloProtokolu.value
        : this.cisloProtokolu,
    pirko: pirko ?? this.pirko,
    vysledek: vysledek ?? this.vysledek,
    datumVysledku: datumVysledku.present
        ? datumVysledku.value
        : this.datumVysledku,
    protokolSoubor: protokolSoubor.present
        ? protokolSoubor.value
        : this.protokolSoubor,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Vysetreni copyWithCompanion(VysetreniTabulkaCompanion data) {
    return Vysetreni(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      ulovekId: data.ulovekId.present ? data.ulovekId.value : this.ulovekId,
      odebrano: data.odebrano.present ? data.odebrano.value : this.odebrano,
      metoda: data.metoda.present ? data.metoda.value : this.metoda,
      laborator: data.laborator.present ? data.laborator.value : this.laborator,
      cisloProtokolu: data.cisloProtokolu.present
          ? data.cisloProtokolu.value
          : this.cisloProtokolu,
      pirko: data.pirko.present ? data.pirko.value : this.pirko,
      vysledek: data.vysledek.present ? data.vysledek.value : this.vysledek,
      datumVysledku: data.datumVysledku.present
          ? data.datumVysledku.value
          : this.datumVysledku,
      protokolSoubor: data.protokolSoubor.present
          ? data.protokolSoubor.value
          : this.protokolSoubor,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vysetreni(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('ulovekId: $ulovekId, ')
          ..write('odebrano: $odebrano, ')
          ..write('metoda: $metoda, ')
          ..write('laborator: $laborator, ')
          ..write('cisloProtokolu: $cisloProtokolu, ')
          ..write('pirko: $pirko, ')
          ..write('vysledek: $vysledek, ')
          ..write('datumVysledku: $datumVysledku, ')
          ..write('protokolSoubor: $protokolSoubor, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    ulovekId,
    odebrano,
    metoda,
    laborator,
    cisloProtokolu,
    pirko,
    vysledek,
    datumVysledku,
    protokolSoubor,
    poznamka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vysetreni &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.ulovekId == this.ulovekId &&
          other.odebrano == this.odebrano &&
          other.metoda == this.metoda &&
          other.laborator == this.laborator &&
          other.cisloProtokolu == this.cisloProtokolu &&
          other.pirko == this.pirko &&
          other.vysledek == this.vysledek &&
          other.datumVysledku == this.datumVysledku &&
          other.protokolSoubor == this.protokolSoubor &&
          other.poznamka == this.poznamka);
}

class VysetreniTabulkaCompanion extends UpdateCompanion<Vysetreni> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<int> ulovekId;
  final Value<DateTime> odebrano;
  final Value<MetodaVysetreni> metoda;
  final Value<String?> laborator;
  final Value<String?> cisloProtokolu;
  final Value<bool> pirko;
  final Value<VysledekVysetreni> vysledek;
  final Value<DateTime?> datumVysledku;
  final Value<String?> protokolSoubor;
  final Value<String?> poznamka;
  const VysetreniTabulkaCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.ulovekId = const Value.absent(),
    this.odebrano = const Value.absent(),
    this.metoda = const Value.absent(),
    this.laborator = const Value.absent(),
    this.cisloProtokolu = const Value.absent(),
    this.pirko = const Value.absent(),
    this.vysledek = const Value.absent(),
    this.datumVysledku = const Value.absent(),
    this.protokolSoubor = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  VysetreniTabulkaCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required int ulovekId,
    required DateTime odebrano,
    this.metoda = const Value.absent(),
    this.laborator = const Value.absent(),
    this.cisloProtokolu = const Value.absent(),
    this.pirko = const Value.absent(),
    this.vysledek = const Value.absent(),
    this.datumVysledku = const Value.absent(),
    this.protokolSoubor = const Value.absent(),
    this.poznamka = const Value.absent(),
  }) : ulovekId = Value(ulovekId),
       odebrano = Value(odebrano);
  static Insertable<Vysetreni> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<int>? ulovekId,
    Expression<DateTime>? odebrano,
    Expression<String>? metoda,
    Expression<String>? laborator,
    Expression<String>? cisloProtokolu,
    Expression<bool>? pirko,
    Expression<String>? vysledek,
    Expression<DateTime>? datumVysledku,
    Expression<String>? protokolSoubor,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (ulovekId != null) 'ulovek_id': ulovekId,
      if (odebrano != null) 'odebrano': odebrano,
      if (metoda != null) 'metoda': metoda,
      if (laborator != null) 'laborator': laborator,
      if (cisloProtokolu != null) 'cislo_protokolu': cisloProtokolu,
      if (pirko != null) 'pirko': pirko,
      if (vysledek != null) 'vysledek': vysledek,
      if (datumVysledku != null) 'datum_vysledku': datumVysledku,
      if (protokolSoubor != null) 'protokol_soubor': protokolSoubor,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  VysetreniTabulkaCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<int>? ulovekId,
    Value<DateTime>? odebrano,
    Value<MetodaVysetreni>? metoda,
    Value<String?>? laborator,
    Value<String?>? cisloProtokolu,
    Value<bool>? pirko,
    Value<VysledekVysetreni>? vysledek,
    Value<DateTime?>? datumVysledku,
    Value<String?>? protokolSoubor,
    Value<String?>? poznamka,
  }) {
    return VysetreniTabulkaCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      ulovekId: ulovekId ?? this.ulovekId,
      odebrano: odebrano ?? this.odebrano,
      metoda: metoda ?? this.metoda,
      laborator: laborator ?? this.laborator,
      cisloProtokolu: cisloProtokolu ?? this.cisloProtokolu,
      pirko: pirko ?? this.pirko,
      vysledek: vysledek ?? this.vysledek,
      datumVysledku: datumVysledku ?? this.datumVysledku,
      protokolSoubor: protokolSoubor ?? this.protokolSoubor,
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
    if (ulovekId.present) {
      map['ulovek_id'] = Variable<int>(ulovekId.value);
    }
    if (odebrano.present) {
      map['odebrano'] = Variable<DateTime>(odebrano.value);
    }
    if (metoda.present) {
      map['metoda'] = Variable<String>(
        $VysetreniTabulkaTable.$convertermetoda.toSql(metoda.value),
      );
    }
    if (laborator.present) {
      map['laborator'] = Variable<String>(laborator.value);
    }
    if (cisloProtokolu.present) {
      map['cislo_protokolu'] = Variable<String>(cisloProtokolu.value);
    }
    if (pirko.present) {
      map['pirko'] = Variable<bool>(pirko.value);
    }
    if (vysledek.present) {
      map['vysledek'] = Variable<String>(
        $VysetreniTabulkaTable.$convertervysledek.toSql(vysledek.value),
      );
    }
    if (datumVysledku.present) {
      map['datum_vysledku'] = Variable<DateTime>(datumVysledku.value);
    }
    if (protokolSoubor.present) {
      map['protokol_soubor'] = Variable<String>(protokolSoubor.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VysetreniTabulkaCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('ulovekId: $ulovekId, ')
          ..write('odebrano: $odebrano, ')
          ..write('metoda: $metoda, ')
          ..write('laborator: $laborator, ')
          ..write('cisloProtokolu: $cisloProtokolu, ')
          ..write('pirko: $pirko, ')
          ..write('vysledek: $vysledek, ')
          ..write('datumVysledku: $datumVysledku, ')
          ..write('protokolSoubor: $protokolSoubor, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }
}

class $NalozeniTabulkaTable extends NalozeniTabulka
    with TableInfo<$NalozeniTabulkaTable, Nalozeni> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NalozeniTabulkaTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _ulovekIdMeta = const VerificationMeta(
    'ulovekId',
  );
  @override
  late final GeneratedColumn<int> ulovekId = GeneratedColumn<int>(
    'ulovek_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ulovky (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TypNalozeni, String> typ =
      GeneratedColumn<String>(
        'typ',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TypNalozeni>($NalozeniTabulkaTable.$convertertyp);
  @override
  late final GeneratedColumnWithTypeConverter<OdberatelVKuzi?, String>
  odberatelTyp =
      GeneratedColumn<String>(
        'odberatel_typ',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<OdberatelVKuzi?>(
        $NalozeniTabulkaTable.$converterodberatelTypn,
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
  static const VerificationMeta _odberatelMeta = const VerificationMeta(
    'odberatel',
  );
  @override
  late final GeneratedColumn<String> odberatel = GeneratedColumn<String>(
    'odberatel',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _odberatelAdresaMeta = const VerificationMeta(
    'odberatelAdresa',
  );
  @override
  late final GeneratedColumn<String> odberatelAdresa = GeneratedColumn<String>(
    'odberatel_adresa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mnozstviKgMeta = const VerificationMeta(
    'mnozstviKg',
  );
  @override
  late final GeneratedColumn<double> mnozstviKg = GeneratedColumn<double>(
    'mnozstvi_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cenaKcMeta = const VerificationMeta('cenaKc');
  @override
  late final GeneratedColumn<double> cenaKc = GeneratedColumn<double>(
    'cena_kc',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dokladMeta = const VerificationMeta('doklad');
  @override
  late final GeneratedColumn<String> doklad = GeneratedColumn<String>(
    'doklad',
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
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    ulovekId,
    typ,
    odberatelTyp,
    datum,
    odberatel,
    odberatelAdresa,
    mnozstviKg,
    cenaKc,
    doklad,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nalozeni';
  @override
  VerificationContext validateIntegrity(
    Insertable<Nalozeni> instance, {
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
    if (data.containsKey('ulovek_id')) {
      context.handle(
        _ulovekIdMeta,
        ulovekId.isAcceptableOrUnknown(data['ulovek_id']!, _ulovekIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ulovekIdMeta);
    }
    if (data.containsKey('datum')) {
      context.handle(
        _datumMeta,
        datum.isAcceptableOrUnknown(data['datum']!, _datumMeta),
      );
    } else if (isInserting) {
      context.missing(_datumMeta);
    }
    if (data.containsKey('odberatel')) {
      context.handle(
        _odberatelMeta,
        odberatel.isAcceptableOrUnknown(data['odberatel']!, _odberatelMeta),
      );
    }
    if (data.containsKey('odberatel_adresa')) {
      context.handle(
        _odberatelAdresaMeta,
        odberatelAdresa.isAcceptableOrUnknown(
          data['odberatel_adresa']!,
          _odberatelAdresaMeta,
        ),
      );
    }
    if (data.containsKey('mnozstvi_kg')) {
      context.handle(
        _mnozstviKgMeta,
        mnozstviKg.isAcceptableOrUnknown(data['mnozstvi_kg']!, _mnozstviKgMeta),
      );
    }
    if (data.containsKey('cena_kc')) {
      context.handle(
        _cenaKcMeta,
        cenaKc.isAcceptableOrUnknown(data['cena_kc']!, _cenaKcMeta),
      );
    }
    if (data.containsKey('doklad')) {
      context.handle(
        _dokladMeta,
        doklad.isAcceptableOrUnknown(data['doklad']!, _dokladMeta),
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
  Nalozeni map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Nalozeni(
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
      ulovekId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ulovek_id'],
      )!,
      typ: $NalozeniTabulkaTable.$convertertyp.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}typ'],
        )!,
      ),
      odberatelTyp: $NalozeniTabulkaTable.$converterodberatelTypn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}odberatel_typ'],
        ),
      ),
      datum: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}datum'],
      )!,
      odberatel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}odberatel'],
      ),
      odberatelAdresa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}odberatel_adresa'],
      ),
      mnozstviKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mnozstvi_kg'],
      ),
      cenaKc: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cena_kc'],
      ),
      doklad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doklad'],
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $NalozeniTabulkaTable createAlias(String alias) {
    return $NalozeniTabulkaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TypNalozeni, String, String> $convertertyp =
      const EnumNameConverter<TypNalozeni>(TypNalozeni.values);
  static JsonTypeConverter2<OdberatelVKuzi, String, String>
  $converterodberatelTyp = const EnumNameConverter<OdberatelVKuzi>(
    OdberatelVKuzi.values,
  );
  static JsonTypeConverter2<OdberatelVKuzi?, String?, String?>
  $converterodberatelTypn = JsonTypeConverter2.asNullable(
    $converterodberatelTyp,
  );
}

class Nalozeni extends DataClass implements Insertable<Nalozeni> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final int ulovekId;
  final TypNalozeni typ;
  final OdberatelVKuzi? odberatelTyp;
  final DateTime datum;

  /// Jméno nebo firma odběratele, u likvidace asanační podnik.
  final String? odberatel;
  final String? odberatelAdresa;
  final double? mnozstviKg;
  final double? cenaKc;
  final String? doklad;
  final String? poznamka;
  const Nalozeni({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.ulovekId,
    required this.typ,
    this.odberatelTyp,
    required this.datum,
    this.odberatel,
    this.odberatelAdresa,
    this.mnozstviKg,
    this.cenaKc,
    this.doklad,
    this.poznamka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    map['ulovek_id'] = Variable<int>(ulovekId);
    {
      map['typ'] = Variable<String>(
        $NalozeniTabulkaTable.$convertertyp.toSql(typ),
      );
    }
    if (!nullToAbsent || odberatelTyp != null) {
      map['odberatel_typ'] = Variable<String>(
        $NalozeniTabulkaTable.$converterodberatelTypn.toSql(odberatelTyp),
      );
    }
    map['datum'] = Variable<DateTime>(datum);
    if (!nullToAbsent || odberatel != null) {
      map['odberatel'] = Variable<String>(odberatel);
    }
    if (!nullToAbsent || odberatelAdresa != null) {
      map['odberatel_adresa'] = Variable<String>(odberatelAdresa);
    }
    if (!nullToAbsent || mnozstviKg != null) {
      map['mnozstvi_kg'] = Variable<double>(mnozstviKg);
    }
    if (!nullToAbsent || cenaKc != null) {
      map['cena_kc'] = Variable<double>(cenaKc);
    }
    if (!nullToAbsent || doklad != null) {
      map['doklad'] = Variable<String>(doklad);
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  NalozeniTabulkaCompanion toCompanion(bool nullToAbsent) {
    return NalozeniTabulkaCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      ulovekId: Value(ulovekId),
      typ: Value(typ),
      odberatelTyp: odberatelTyp == null && nullToAbsent
          ? const Value.absent()
          : Value(odberatelTyp),
      datum: Value(datum),
      odberatel: odberatel == null && nullToAbsent
          ? const Value.absent()
          : Value(odberatel),
      odberatelAdresa: odberatelAdresa == null && nullToAbsent
          ? const Value.absent()
          : Value(odberatelAdresa),
      mnozstviKg: mnozstviKg == null && nullToAbsent
          ? const Value.absent()
          : Value(mnozstviKg),
      cenaKc: cenaKc == null && nullToAbsent
          ? const Value.absent()
          : Value(cenaKc),
      doklad: doklad == null && nullToAbsent
          ? const Value.absent()
          : Value(doklad),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Nalozeni.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Nalozeni(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      ulovekId: serializer.fromJson<int>(json['ulovekId']),
      typ: $NalozeniTabulkaTable.$convertertyp.fromJson(
        serializer.fromJson<String>(json['typ']),
      ),
      odberatelTyp: $NalozeniTabulkaTable.$converterodberatelTypn.fromJson(
        serializer.fromJson<String?>(json['odberatelTyp']),
      ),
      datum: serializer.fromJson<DateTime>(json['datum']),
      odberatel: serializer.fromJson<String?>(json['odberatel']),
      odberatelAdresa: serializer.fromJson<String?>(json['odberatelAdresa']),
      mnozstviKg: serializer.fromJson<double?>(json['mnozstviKg']),
      cenaKc: serializer.fromJson<double?>(json['cenaKc']),
      doklad: serializer.fromJson<String?>(json['doklad']),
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
      'ulovekId': serializer.toJson<int>(ulovekId),
      'typ': serializer.toJson<String>(
        $NalozeniTabulkaTable.$convertertyp.toJson(typ),
      ),
      'odberatelTyp': serializer.toJson<String?>(
        $NalozeniTabulkaTable.$converterodberatelTypn.toJson(odberatelTyp),
      ),
      'datum': serializer.toJson<DateTime>(datum),
      'odberatel': serializer.toJson<String?>(odberatel),
      'odberatelAdresa': serializer.toJson<String?>(odberatelAdresa),
      'mnozstviKg': serializer.toJson<double?>(mnozstviKg),
      'cenaKc': serializer.toJson<double?>(cenaKc),
      'doklad': serializer.toJson<String?>(doklad),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Nalozeni copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    int? ulovekId,
    TypNalozeni? typ,
    Value<OdberatelVKuzi?> odberatelTyp = const Value.absent(),
    DateTime? datum,
    Value<String?> odberatel = const Value.absent(),
    Value<String?> odberatelAdresa = const Value.absent(),
    Value<double?> mnozstviKg = const Value.absent(),
    Value<double?> cenaKc = const Value.absent(),
    Value<String?> doklad = const Value.absent(),
    Value<String?> poznamka = const Value.absent(),
  }) => Nalozeni(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    ulovekId: ulovekId ?? this.ulovekId,
    typ: typ ?? this.typ,
    odberatelTyp: odberatelTyp.present ? odberatelTyp.value : this.odberatelTyp,
    datum: datum ?? this.datum,
    odberatel: odberatel.present ? odberatel.value : this.odberatel,
    odberatelAdresa: odberatelAdresa.present
        ? odberatelAdresa.value
        : this.odberatelAdresa,
    mnozstviKg: mnozstviKg.present ? mnozstviKg.value : this.mnozstviKg,
    cenaKc: cenaKc.present ? cenaKc.value : this.cenaKc,
    doklad: doklad.present ? doklad.value : this.doklad,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Nalozeni copyWithCompanion(NalozeniTabulkaCompanion data) {
    return Nalozeni(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      ulovekId: data.ulovekId.present ? data.ulovekId.value : this.ulovekId,
      typ: data.typ.present ? data.typ.value : this.typ,
      odberatelTyp: data.odberatelTyp.present
          ? data.odberatelTyp.value
          : this.odberatelTyp,
      datum: data.datum.present ? data.datum.value : this.datum,
      odberatel: data.odberatel.present ? data.odberatel.value : this.odberatel,
      odberatelAdresa: data.odberatelAdresa.present
          ? data.odberatelAdresa.value
          : this.odberatelAdresa,
      mnozstviKg: data.mnozstviKg.present
          ? data.mnozstviKg.value
          : this.mnozstviKg,
      cenaKc: data.cenaKc.present ? data.cenaKc.value : this.cenaKc,
      doklad: data.doklad.present ? data.doklad.value : this.doklad,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Nalozeni(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('ulovekId: $ulovekId, ')
          ..write('typ: $typ, ')
          ..write('odberatelTyp: $odberatelTyp, ')
          ..write('datum: $datum, ')
          ..write('odberatel: $odberatel, ')
          ..write('odberatelAdresa: $odberatelAdresa, ')
          ..write('mnozstviKg: $mnozstviKg, ')
          ..write('cenaKc: $cenaKc, ')
          ..write('doklad: $doklad, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    ulovekId,
    typ,
    odberatelTyp,
    datum,
    odberatel,
    odberatelAdresa,
    mnozstviKg,
    cenaKc,
    doklad,
    poznamka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Nalozeni &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.ulovekId == this.ulovekId &&
          other.typ == this.typ &&
          other.odberatelTyp == this.odberatelTyp &&
          other.datum == this.datum &&
          other.odberatel == this.odberatel &&
          other.odberatelAdresa == this.odberatelAdresa &&
          other.mnozstviKg == this.mnozstviKg &&
          other.cenaKc == this.cenaKc &&
          other.doklad == this.doklad &&
          other.poznamka == this.poznamka);
}

class NalozeniTabulkaCompanion extends UpdateCompanion<Nalozeni> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<int> ulovekId;
  final Value<TypNalozeni> typ;
  final Value<OdberatelVKuzi?> odberatelTyp;
  final Value<DateTime> datum;
  final Value<String?> odberatel;
  final Value<String?> odberatelAdresa;
  final Value<double?> mnozstviKg;
  final Value<double?> cenaKc;
  final Value<String?> doklad;
  final Value<String?> poznamka;
  const NalozeniTabulkaCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.ulovekId = const Value.absent(),
    this.typ = const Value.absent(),
    this.odberatelTyp = const Value.absent(),
    this.datum = const Value.absent(),
    this.odberatel = const Value.absent(),
    this.odberatelAdresa = const Value.absent(),
    this.mnozstviKg = const Value.absent(),
    this.cenaKc = const Value.absent(),
    this.doklad = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  NalozeniTabulkaCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required int ulovekId,
    required TypNalozeni typ,
    this.odberatelTyp = const Value.absent(),
    required DateTime datum,
    this.odberatel = const Value.absent(),
    this.odberatelAdresa = const Value.absent(),
    this.mnozstviKg = const Value.absent(),
    this.cenaKc = const Value.absent(),
    this.doklad = const Value.absent(),
    this.poznamka = const Value.absent(),
  }) : ulovekId = Value(ulovekId),
       typ = Value(typ),
       datum = Value(datum);
  static Insertable<Nalozeni> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<int>? ulovekId,
    Expression<String>? typ,
    Expression<String>? odberatelTyp,
    Expression<DateTime>? datum,
    Expression<String>? odberatel,
    Expression<String>? odberatelAdresa,
    Expression<double>? mnozstviKg,
    Expression<double>? cenaKc,
    Expression<String>? doklad,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (ulovekId != null) 'ulovek_id': ulovekId,
      if (typ != null) 'typ': typ,
      if (odberatelTyp != null) 'odberatel_typ': odberatelTyp,
      if (datum != null) 'datum': datum,
      if (odberatel != null) 'odberatel': odberatel,
      if (odberatelAdresa != null) 'odberatel_adresa': odberatelAdresa,
      if (mnozstviKg != null) 'mnozstvi_kg': mnozstviKg,
      if (cenaKc != null) 'cena_kc': cenaKc,
      if (doklad != null) 'doklad': doklad,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  NalozeniTabulkaCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<int>? ulovekId,
    Value<TypNalozeni>? typ,
    Value<OdberatelVKuzi?>? odberatelTyp,
    Value<DateTime>? datum,
    Value<String?>? odberatel,
    Value<String?>? odberatelAdresa,
    Value<double?>? mnozstviKg,
    Value<double?>? cenaKc,
    Value<String?>? doklad,
    Value<String?>? poznamka,
  }) {
    return NalozeniTabulkaCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      ulovekId: ulovekId ?? this.ulovekId,
      typ: typ ?? this.typ,
      odberatelTyp: odberatelTyp ?? this.odberatelTyp,
      datum: datum ?? this.datum,
      odberatel: odberatel ?? this.odberatel,
      odberatelAdresa: odberatelAdresa ?? this.odberatelAdresa,
      mnozstviKg: mnozstviKg ?? this.mnozstviKg,
      cenaKc: cenaKc ?? this.cenaKc,
      doklad: doklad ?? this.doklad,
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
    if (ulovekId.present) {
      map['ulovek_id'] = Variable<int>(ulovekId.value);
    }
    if (typ.present) {
      map['typ'] = Variable<String>(
        $NalozeniTabulkaTable.$convertertyp.toSql(typ.value),
      );
    }
    if (odberatelTyp.present) {
      map['odberatel_typ'] = Variable<String>(
        $NalozeniTabulkaTable.$converterodberatelTypn.toSql(odberatelTyp.value),
      );
    }
    if (datum.present) {
      map['datum'] = Variable<DateTime>(datum.value);
    }
    if (odberatel.present) {
      map['odberatel'] = Variable<String>(odberatel.value);
    }
    if (odberatelAdresa.present) {
      map['odberatel_adresa'] = Variable<String>(odberatelAdresa.value);
    }
    if (mnozstviKg.present) {
      map['mnozstvi_kg'] = Variable<double>(mnozstviKg.value);
    }
    if (cenaKc.present) {
      map['cena_kc'] = Variable<double>(cenaKc.value);
    }
    if (doklad.present) {
      map['doklad'] = Variable<String>(doklad.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NalozeniTabulkaCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('ulovekId: $ulovekId, ')
          ..write('typ: $typ, ')
          ..write('odberatelTyp: $odberatelTyp, ')
          ..write('datum: $datum, ')
          ..write('odberatel: $odberatel, ')
          ..write('odberatelAdresa: $odberatelAdresa, ')
          ..write('mnozstviKg: $mnozstviKg, ')
          ..write('cenaKc: $cenaKc, ')
          ..write('doklad: $doklad, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }
}

class $DokladyTable extends Doklady with TableInfo<$DokladyTable, Doklad> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DokladyTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<TypDokladu, String> typ =
      GeneratedColumn<String>(
        'typ',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TypDokladu>($DokladyTable.$convertertyp);
  static const VerificationMeta _nazevMeta = const VerificationMeta('nazev');
  @override
  late final GeneratedColumn<String> nazev = GeneratedColumn<String>(
    'nazev',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cisloMeta = const VerificationMeta('cislo');
  @override
  late final GeneratedColumn<String> cislo = GeneratedColumn<String>(
    'cislo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vydalMeta = const VerificationMeta('vydal');
  @override
  late final GeneratedColumn<String> vydal = GeneratedColumn<String>(
    'vydal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _platnostOdMeta = const VerificationMeta(
    'platnostOd',
  );
  @override
  late final GeneratedColumn<DateTime> platnostOd = GeneratedColumn<DateTime>(
    'platnost_od',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _platnostDoMeta = const VerificationMeta(
    'platnostDo',
  );
  @override
  late final GeneratedColumn<DateTime> platnostDo = GeneratedColumn<DateTime>(
    'platnost_do',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _souborMeta = const VerificationMeta('soubor');
  @override
  late final GeneratedColumn<String> soubor = GeneratedColumn<String>(
    'soubor',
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
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    typ,
    nazev,
    cislo,
    vydal,
    platnostOd,
    platnostDo,
    soubor,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doklady';
  @override
  VerificationContext validateIntegrity(
    Insertable<Doklad> instance, {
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
    }
    if (data.containsKey('cislo')) {
      context.handle(
        _cisloMeta,
        cislo.isAcceptableOrUnknown(data['cislo']!, _cisloMeta),
      );
    }
    if (data.containsKey('vydal')) {
      context.handle(
        _vydalMeta,
        vydal.isAcceptableOrUnknown(data['vydal']!, _vydalMeta),
      );
    }
    if (data.containsKey('platnost_od')) {
      context.handle(
        _platnostOdMeta,
        platnostOd.isAcceptableOrUnknown(data['platnost_od']!, _platnostOdMeta),
      );
    }
    if (data.containsKey('platnost_do')) {
      context.handle(
        _platnostDoMeta,
        platnostDo.isAcceptableOrUnknown(data['platnost_do']!, _platnostDoMeta),
      );
    }
    if (data.containsKey('soubor')) {
      context.handle(
        _souborMeta,
        soubor.isAcceptableOrUnknown(data['soubor']!, _souborMeta),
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
  Doklad map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Doklad(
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
      typ: $DokladyTable.$convertertyp.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}typ'],
        )!,
      ),
      nazev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nazev'],
      ),
      cislo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cislo'],
      ),
      vydal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vydal'],
      ),
      platnostOd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}platnost_od'],
      ),
      platnostDo: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}platnost_do'],
      ),
      soubor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}soubor'],
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $DokladyTable createAlias(String alias) {
    return $DokladyTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TypDokladu, String, String> $convertertyp =
      const EnumNameConverter<TypDokladu>(TypDokladu.values);
}

class Doklad extends DataClass implements Insertable<Doklad> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final TypDokladu typ;

  /// Vlastní název (u typu Jiný doklad, nebo upřesnění).
  final String? nazev;
  final String? cislo;
  final String? vydal;
  final DateTime? platnostOd;

  /// Konec platnosti. Prázdné = platí bez omezení.
  final DateTime? platnostDo;

  /// Cesta k PDF nebo fotce dokladu v úložišti aplikace.
  final String? soubor;
  final String? poznamka;
  const Doklad({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.typ,
    this.nazev,
    this.cislo,
    this.vydal,
    this.platnostOd,
    this.platnostDo,
    this.soubor,
    this.poznamka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    {
      map['typ'] = Variable<String>($DokladyTable.$convertertyp.toSql(typ));
    }
    if (!nullToAbsent || nazev != null) {
      map['nazev'] = Variable<String>(nazev);
    }
    if (!nullToAbsent || cislo != null) {
      map['cislo'] = Variable<String>(cislo);
    }
    if (!nullToAbsent || vydal != null) {
      map['vydal'] = Variable<String>(vydal);
    }
    if (!nullToAbsent || platnostOd != null) {
      map['platnost_od'] = Variable<DateTime>(platnostOd);
    }
    if (!nullToAbsent || platnostDo != null) {
      map['platnost_do'] = Variable<DateTime>(platnostDo);
    }
    if (!nullToAbsent || soubor != null) {
      map['soubor'] = Variable<String>(soubor);
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  DokladyCompanion toCompanion(bool nullToAbsent) {
    return DokladyCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      typ: Value(typ),
      nazev: nazev == null && nullToAbsent
          ? const Value.absent()
          : Value(nazev),
      cislo: cislo == null && nullToAbsent
          ? const Value.absent()
          : Value(cislo),
      vydal: vydal == null && nullToAbsent
          ? const Value.absent()
          : Value(vydal),
      platnostOd: platnostOd == null && nullToAbsent
          ? const Value.absent()
          : Value(platnostOd),
      platnostDo: platnostDo == null && nullToAbsent
          ? const Value.absent()
          : Value(platnostDo),
      soubor: soubor == null && nullToAbsent
          ? const Value.absent()
          : Value(soubor),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Doklad.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Doklad(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      typ: $DokladyTable.$convertertyp.fromJson(
        serializer.fromJson<String>(json['typ']),
      ),
      nazev: serializer.fromJson<String?>(json['nazev']),
      cislo: serializer.fromJson<String?>(json['cislo']),
      vydal: serializer.fromJson<String?>(json['vydal']),
      platnostOd: serializer.fromJson<DateTime?>(json['platnostOd']),
      platnostDo: serializer.fromJson<DateTime?>(json['platnostDo']),
      soubor: serializer.fromJson<String?>(json['soubor']),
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
      'typ': serializer.toJson<String>($DokladyTable.$convertertyp.toJson(typ)),
      'nazev': serializer.toJson<String?>(nazev),
      'cislo': serializer.toJson<String?>(cislo),
      'vydal': serializer.toJson<String?>(vydal),
      'platnostOd': serializer.toJson<DateTime?>(platnostOd),
      'platnostDo': serializer.toJson<DateTime?>(platnostDo),
      'soubor': serializer.toJson<String?>(soubor),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Doklad copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    TypDokladu? typ,
    Value<String?> nazev = const Value.absent(),
    Value<String?> cislo = const Value.absent(),
    Value<String?> vydal = const Value.absent(),
    Value<DateTime?> platnostOd = const Value.absent(),
    Value<DateTime?> platnostDo = const Value.absent(),
    Value<String?> soubor = const Value.absent(),
    Value<String?> poznamka = const Value.absent(),
  }) => Doklad(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    typ: typ ?? this.typ,
    nazev: nazev.present ? nazev.value : this.nazev,
    cislo: cislo.present ? cislo.value : this.cislo,
    vydal: vydal.present ? vydal.value : this.vydal,
    platnostOd: platnostOd.present ? platnostOd.value : this.platnostOd,
    platnostDo: platnostDo.present ? platnostDo.value : this.platnostDo,
    soubor: soubor.present ? soubor.value : this.soubor,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Doklad copyWithCompanion(DokladyCompanion data) {
    return Doklad(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      typ: data.typ.present ? data.typ.value : this.typ,
      nazev: data.nazev.present ? data.nazev.value : this.nazev,
      cislo: data.cislo.present ? data.cislo.value : this.cislo,
      vydal: data.vydal.present ? data.vydal.value : this.vydal,
      platnostOd: data.platnostOd.present
          ? data.platnostOd.value
          : this.platnostOd,
      platnostDo: data.platnostDo.present
          ? data.platnostDo.value
          : this.platnostDo,
      soubor: data.soubor.present ? data.soubor.value : this.soubor,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Doklad(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('typ: $typ, ')
          ..write('nazev: $nazev, ')
          ..write('cislo: $cislo, ')
          ..write('vydal: $vydal, ')
          ..write('platnostOd: $platnostOd, ')
          ..write('platnostDo: $platnostDo, ')
          ..write('soubor: $soubor, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    typ,
    nazev,
    cislo,
    vydal,
    platnostOd,
    platnostDo,
    soubor,
    poznamka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Doklad &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.typ == this.typ &&
          other.nazev == this.nazev &&
          other.cislo == this.cislo &&
          other.vydal == this.vydal &&
          other.platnostOd == this.platnostOd &&
          other.platnostDo == this.platnostDo &&
          other.soubor == this.soubor &&
          other.poznamka == this.poznamka);
}

class DokladyCompanion extends UpdateCompanion<Doklad> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<TypDokladu> typ;
  final Value<String?> nazev;
  final Value<String?> cislo;
  final Value<String?> vydal;
  final Value<DateTime?> platnostOd;
  final Value<DateTime?> platnostDo;
  final Value<String?> soubor;
  final Value<String?> poznamka;
  const DokladyCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.typ = const Value.absent(),
    this.nazev = const Value.absent(),
    this.cislo = const Value.absent(),
    this.vydal = const Value.absent(),
    this.platnostOd = const Value.absent(),
    this.platnostDo = const Value.absent(),
    this.soubor = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  DokladyCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required TypDokladu typ,
    this.nazev = const Value.absent(),
    this.cislo = const Value.absent(),
    this.vydal = const Value.absent(),
    this.platnostOd = const Value.absent(),
    this.platnostDo = const Value.absent(),
    this.soubor = const Value.absent(),
    this.poznamka = const Value.absent(),
  }) : typ = Value(typ);
  static Insertable<Doklad> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<String>? typ,
    Expression<String>? nazev,
    Expression<String>? cislo,
    Expression<String>? vydal,
    Expression<DateTime>? platnostOd,
    Expression<DateTime>? platnostDo,
    Expression<String>? soubor,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (typ != null) 'typ': typ,
      if (nazev != null) 'nazev': nazev,
      if (cislo != null) 'cislo': cislo,
      if (vydal != null) 'vydal': vydal,
      if (platnostOd != null) 'platnost_od': platnostOd,
      if (platnostDo != null) 'platnost_do': platnostDo,
      if (soubor != null) 'soubor': soubor,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  DokladyCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<TypDokladu>? typ,
    Value<String?>? nazev,
    Value<String?>? cislo,
    Value<String?>? vydal,
    Value<DateTime?>? platnostOd,
    Value<DateTime?>? platnostDo,
    Value<String?>? soubor,
    Value<String?>? poznamka,
  }) {
    return DokladyCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      typ: typ ?? this.typ,
      nazev: nazev ?? this.nazev,
      cislo: cislo ?? this.cislo,
      vydal: vydal ?? this.vydal,
      platnostOd: platnostOd ?? this.platnostOd,
      platnostDo: platnostDo ?? this.platnostDo,
      soubor: soubor ?? this.soubor,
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
    if (typ.present) {
      map['typ'] = Variable<String>(
        $DokladyTable.$convertertyp.toSql(typ.value),
      );
    }
    if (nazev.present) {
      map['nazev'] = Variable<String>(nazev.value);
    }
    if (cislo.present) {
      map['cislo'] = Variable<String>(cislo.value);
    }
    if (vydal.present) {
      map['vydal'] = Variable<String>(vydal.value);
    }
    if (platnostOd.present) {
      map['platnost_od'] = Variable<DateTime>(platnostOd.value);
    }
    if (platnostDo.present) {
      map['platnost_do'] = Variable<DateTime>(platnostDo.value);
    }
    if (soubor.present) {
      map['soubor'] = Variable<String>(soubor.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DokladyCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('typ: $typ, ')
          ..write('nazev: $nazev, ')
          ..write('cislo: $cislo, ')
          ..write('vydal: $vydal, ')
          ..write('platnostOd: $platnostOd, ')
          ..write('platnostDo: $platnostDo, ')
          ..write('soubor: $soubor, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }
}

class $PlanLovuTabulkaTable extends PlanLovuTabulka
    with TableInfo<$PlanLovuTabulkaTable, PolozkaPlanuLovu> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanLovuTabulkaTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sezonaMeta = const VerificationMeta('sezona');
  @override
  late final GeneratedColumn<int> sezona = GeneratedColumn<int>(
    'sezona',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _druhMeta = const VerificationMeta('druh');
  @override
  late final GeneratedColumn<String> druh = GeneratedColumn<String>(
    'druh',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _polozkaMeta = const VerificationMeta(
    'polozka',
  );
  @override
  late final GeneratedColumn<String> polozka = GeneratedColumn<String>(
    'polozka',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kusuMeta = const VerificationMeta('kusu');
  @override
  late final GeneratedColumn<int> kusu = GeneratedColumn<int>(
    'kusu',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    honitbaId,
    sezona,
    druh,
    polozka,
    kusu,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_lovu';
  @override
  VerificationContext validateIntegrity(
    Insertable<PolozkaPlanuLovu> instance, {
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
    if (data.containsKey('sezona')) {
      context.handle(
        _sezonaMeta,
        sezona.isAcceptableOrUnknown(data['sezona']!, _sezonaMeta),
      );
    } else if (isInserting) {
      context.missing(_sezonaMeta);
    }
    if (data.containsKey('druh')) {
      context.handle(
        _druhMeta,
        druh.isAcceptableOrUnknown(data['druh']!, _druhMeta),
      );
    } else if (isInserting) {
      context.missing(_druhMeta);
    }
    if (data.containsKey('polozka')) {
      context.handle(
        _polozkaMeta,
        polozka.isAcceptableOrUnknown(data['polozka']!, _polozkaMeta),
      );
    } else if (isInserting) {
      context.missing(_polozkaMeta);
    }
    if (data.containsKey('kusu')) {
      context.handle(
        _kusuMeta,
        kusu.isAcceptableOrUnknown(data['kusu']!, _kusuMeta),
      );
    } else if (isInserting) {
      context.missing(_kusuMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {honitbaId, sezona, druh, polozka},
  ];
  @override
  PolozkaPlanuLovu map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PolozkaPlanuLovu(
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
      sezona: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sezona'],
      )!,
      druh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}druh'],
      )!,
      polozka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}polozka'],
      )!,
      kusu: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kusu'],
      )!,
    );
  }

  @override
  $PlanLovuTabulkaTable createAlias(String alias) {
    return $PlanLovuTabulkaTable(attachedDatabase, alias);
  }
}

class PolozkaPlanuLovu extends DataClass
    implements Insertable<PolozkaPlanuLovu> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final int honitbaId;

  /// Rok, ve kterém hospodářský rok začíná (2026 = 1. 4. 2026 – 31. 3. 2027).
  final int sezona;
  final String druh;
  final String polozka;
  final int kusu;
  const PolozkaPlanuLovu({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.honitbaId,
    required this.sezona,
    required this.druh,
    required this.polozka,
    required this.kusu,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    map['honitba_id'] = Variable<int>(honitbaId);
    map['sezona'] = Variable<int>(sezona);
    map['druh'] = Variable<String>(druh);
    map['polozka'] = Variable<String>(polozka);
    map['kusu'] = Variable<int>(kusu);
    return map;
  }

  PlanLovuTabulkaCompanion toCompanion(bool nullToAbsent) {
    return PlanLovuTabulkaCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      honitbaId: Value(honitbaId),
      sezona: Value(sezona),
      druh: Value(druh),
      polozka: Value(polozka),
      kusu: Value(kusu),
    );
  }

  factory PolozkaPlanuLovu.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PolozkaPlanuLovu(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      honitbaId: serializer.fromJson<int>(json['honitbaId']),
      sezona: serializer.fromJson<int>(json['sezona']),
      druh: serializer.fromJson<String>(json['druh']),
      polozka: serializer.fromJson<String>(json['polozka']),
      kusu: serializer.fromJson<int>(json['kusu']),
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
      'sezona': serializer.toJson<int>(sezona),
      'druh': serializer.toJson<String>(druh),
      'polozka': serializer.toJson<String>(polozka),
      'kusu': serializer.toJson<int>(kusu),
    };
  }

  PolozkaPlanuLovu copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    int? honitbaId,
    int? sezona,
    String? druh,
    String? polozka,
    int? kusu,
  }) => PolozkaPlanuLovu(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    honitbaId: honitbaId ?? this.honitbaId,
    sezona: sezona ?? this.sezona,
    druh: druh ?? this.druh,
    polozka: polozka ?? this.polozka,
    kusu: kusu ?? this.kusu,
  );
  PolozkaPlanuLovu copyWithCompanion(PlanLovuTabulkaCompanion data) {
    return PolozkaPlanuLovu(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      honitbaId: data.honitbaId.present ? data.honitbaId.value : this.honitbaId,
      sezona: data.sezona.present ? data.sezona.value : this.sezona,
      druh: data.druh.present ? data.druh.value : this.druh,
      polozka: data.polozka.present ? data.polozka.value : this.polozka,
      kusu: data.kusu.present ? data.kusu.value : this.kusu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PolozkaPlanuLovu(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaId: $honitbaId, ')
          ..write('sezona: $sezona, ')
          ..write('druh: $druh, ')
          ..write('polozka: $polozka, ')
          ..write('kusu: $kusu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    honitbaId,
    sezona,
    druh,
    polozka,
    kusu,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PolozkaPlanuLovu &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.honitbaId == this.honitbaId &&
          other.sezona == this.sezona &&
          other.druh == this.druh &&
          other.polozka == this.polozka &&
          other.kusu == this.kusu);
}

class PlanLovuTabulkaCompanion extends UpdateCompanion<PolozkaPlanuLovu> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<int> honitbaId;
  final Value<int> sezona;
  final Value<String> druh;
  final Value<String> polozka;
  final Value<int> kusu;
  const PlanLovuTabulkaCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.honitbaId = const Value.absent(),
    this.sezona = const Value.absent(),
    this.druh = const Value.absent(),
    this.polozka = const Value.absent(),
    this.kusu = const Value.absent(),
  });
  PlanLovuTabulkaCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required int honitbaId,
    required int sezona,
    required String druh,
    required String polozka,
    required int kusu,
  }) : honitbaId = Value(honitbaId),
       sezona = Value(sezona),
       druh = Value(druh),
       polozka = Value(polozka),
       kusu = Value(kusu);
  static Insertable<PolozkaPlanuLovu> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<int>? honitbaId,
    Expression<int>? sezona,
    Expression<String>? druh,
    Expression<String>? polozka,
    Expression<int>? kusu,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (honitbaId != null) 'honitba_id': honitbaId,
      if (sezona != null) 'sezona': sezona,
      if (druh != null) 'druh': druh,
      if (polozka != null) 'polozka': polozka,
      if (kusu != null) 'kusu': kusu,
    });
  }

  PlanLovuTabulkaCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<int>? honitbaId,
    Value<int>? sezona,
    Value<String>? druh,
    Value<String>? polozka,
    Value<int>? kusu,
  }) {
    return PlanLovuTabulkaCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      honitbaId: honitbaId ?? this.honitbaId,
      sezona: sezona ?? this.sezona,
      druh: druh ?? this.druh,
      polozka: polozka ?? this.polozka,
      kusu: kusu ?? this.kusu,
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
    if (sezona.present) {
      map['sezona'] = Variable<int>(sezona.value);
    }
    if (druh.present) {
      map['druh'] = Variable<String>(druh.value);
    }
    if (polozka.present) {
      map['polozka'] = Variable<String>(polozka.value);
    }
    if (kusu.present) {
      map['kusu'] = Variable<int>(kusu.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanLovuTabulkaCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaId: $honitbaId, ')
          ..write('sezona: $sezona, ')
          ..write('druh: $druh, ')
          ..write('polozka: $polozka, ')
          ..write('kusu: $kusu')
          ..write(')'))
        .toString();
  }
}

class $KontaktyHonitebTable extends KontaktyHoniteb
    with TableInfo<$KontaktyHonitebTable, KontaktHonitby> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KontaktyHonitebTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _honitbaKodMeta = const VerificationMeta(
    'honitbaKod',
  );
  @override
  late final GeneratedColumn<String> honitbaKod = GeneratedColumn<String>(
    'honitba_kod',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _honitbaNazevMeta = const VerificationMeta(
    'honitbaNazev',
  );
  @override
  late final GeneratedColumn<String> honitbaNazev = GeneratedColumn<String>(
    'honitba_nazev',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoleKontaktu, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RoleKontaktu>($KontaktyHonitebTable.$converterrole);
  static const VerificationMeta _jmenoMeta = const VerificationMeta('jmeno');
  @override
  late final GeneratedColumn<String> jmeno = GeneratedColumn<String>(
    'jmeno',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _organizaceMeta = const VerificationMeta(
    'organizace',
  );
  @override
  late final GeneratedColumn<String> organizace = GeneratedColumn<String>(
    'organizace',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telefonMeta = const VerificationMeta(
    'telefon',
  );
  @override
  late final GeneratedColumn<String> telefon = GeneratedColumn<String>(
    'telefon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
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
  static const VerificationMeta _zNliMeta = const VerificationMeta('zNli');
  @override
  late final GeneratedColumn<bool> zNli = GeneratedColumn<bool>(
    'z_nli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("z_nli" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    vytvoreno,
    zmeneno,
    id,
    honitbaKod,
    honitbaNazev,
    role,
    jmeno,
    organizace,
    telefon,
    email,
    poznamka,
    zNli,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kontakty_honiteb';
  @override
  VerificationContext validateIntegrity(
    Insertable<KontaktHonitby> instance, {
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
    if (data.containsKey('honitba_kod')) {
      context.handle(
        _honitbaKodMeta,
        honitbaKod.isAcceptableOrUnknown(data['honitba_kod']!, _honitbaKodMeta),
      );
    } else if (isInserting) {
      context.missing(_honitbaKodMeta);
    }
    if (data.containsKey('honitba_nazev')) {
      context.handle(
        _honitbaNazevMeta,
        honitbaNazev.isAcceptableOrUnknown(
          data['honitba_nazev']!,
          _honitbaNazevMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_honitbaNazevMeta);
    }
    if (data.containsKey('jmeno')) {
      context.handle(
        _jmenoMeta,
        jmeno.isAcceptableOrUnknown(data['jmeno']!, _jmenoMeta),
      );
    }
    if (data.containsKey('organizace')) {
      context.handle(
        _organizaceMeta,
        organizace.isAcceptableOrUnknown(data['organizace']!, _organizaceMeta),
      );
    }
    if (data.containsKey('telefon')) {
      context.handle(
        _telefonMeta,
        telefon.isAcceptableOrUnknown(data['telefon']!, _telefonMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('poznamka')) {
      context.handle(
        _poznamkaMeta,
        poznamka.isAcceptableOrUnknown(data['poznamka']!, _poznamkaMeta),
      );
    }
    if (data.containsKey('z_nli')) {
      context.handle(
        _zNliMeta,
        zNli.isAcceptableOrUnknown(data['z_nli']!, _zNliMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KontaktHonitby map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KontaktHonitby(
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
      honitbaKod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}honitba_kod'],
      )!,
      honitbaNazev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}honitba_nazev'],
      )!,
      role: $KontaktyHonitebTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      jmeno: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jmeno'],
      ),
      organizace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organizace'],
      ),
      telefon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefon'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
      zNli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}z_nli'],
      )!,
    );
  }

  @override
  $KontaktyHonitebTable createAlias(String alias) {
    return $KontaktyHonitebTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RoleKontaktu, String, String> $converterrole =
      const EnumNameConverter<RoleKontaktu>(RoleKontaktu.values);
}

class KontaktHonitby extends DataClass implements Insertable<KontaktHonitby> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;
  final String honitbaKod;
  final String honitbaNazev;
  final RoleKontaktu role;
  final String? jmeno;

  /// Spolek nebo firma, za kterou osoba mluví.
  final String? organizace;
  final String? telefon;
  final String? email;
  final String? poznamka;

  /// Převzato z evidence NLI. Po ruční úpravě false, aby ho nové stažení
  /// nepřepsalo.
  final bool zNli;
  const KontaktHonitby({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.honitbaKod,
    required this.honitbaNazev,
    required this.role,
    this.jmeno,
    this.organizace,
    this.telefon,
    this.email,
    this.poznamka,
    required this.zNli,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    map['honitba_kod'] = Variable<String>(honitbaKod);
    map['honitba_nazev'] = Variable<String>(honitbaNazev);
    {
      map['role'] = Variable<String>(
        $KontaktyHonitebTable.$converterrole.toSql(role),
      );
    }
    if (!nullToAbsent || jmeno != null) {
      map['jmeno'] = Variable<String>(jmeno);
    }
    if (!nullToAbsent || organizace != null) {
      map['organizace'] = Variable<String>(organizace);
    }
    if (!nullToAbsent || telefon != null) {
      map['telefon'] = Variable<String>(telefon);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    map['z_nli'] = Variable<bool>(zNli);
    return map;
  }

  KontaktyHonitebCompanion toCompanion(bool nullToAbsent) {
    return KontaktyHonitebCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      honitbaKod: Value(honitbaKod),
      honitbaNazev: Value(honitbaNazev),
      role: Value(role),
      jmeno: jmeno == null && nullToAbsent
          ? const Value.absent()
          : Value(jmeno),
      organizace: organizace == null && nullToAbsent
          ? const Value.absent()
          : Value(organizace),
      telefon: telefon == null && nullToAbsent
          ? const Value.absent()
          : Value(telefon),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
      zNli: Value(zNli),
    );
  }

  factory KontaktHonitby.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KontaktHonitby(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      honitbaKod: serializer.fromJson<String>(json['honitbaKod']),
      honitbaNazev: serializer.fromJson<String>(json['honitbaNazev']),
      role: $KontaktyHonitebTable.$converterrole.fromJson(
        serializer.fromJson<String>(json['role']),
      ),
      jmeno: serializer.fromJson<String?>(json['jmeno']),
      organizace: serializer.fromJson<String?>(json['organizace']),
      telefon: serializer.fromJson<String?>(json['telefon']),
      email: serializer.fromJson<String?>(json['email']),
      poznamka: serializer.fromJson<String?>(json['poznamka']),
      zNli: serializer.fromJson<bool>(json['zNli']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vytvoreno': serializer.toJson<DateTime>(vytvoreno),
      'zmeneno': serializer.toJson<DateTime>(zmeneno),
      'id': serializer.toJson<int>(id),
      'honitbaKod': serializer.toJson<String>(honitbaKod),
      'honitbaNazev': serializer.toJson<String>(honitbaNazev),
      'role': serializer.toJson<String>(
        $KontaktyHonitebTable.$converterrole.toJson(role),
      ),
      'jmeno': serializer.toJson<String?>(jmeno),
      'organizace': serializer.toJson<String?>(organizace),
      'telefon': serializer.toJson<String?>(telefon),
      'email': serializer.toJson<String?>(email),
      'poznamka': serializer.toJson<String?>(poznamka),
      'zNli': serializer.toJson<bool>(zNli),
    };
  }

  KontaktHonitby copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    String? honitbaKod,
    String? honitbaNazev,
    RoleKontaktu? role,
    Value<String?> jmeno = const Value.absent(),
    Value<String?> organizace = const Value.absent(),
    Value<String?> telefon = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> poznamka = const Value.absent(),
    bool? zNli,
  }) => KontaktHonitby(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    honitbaKod: honitbaKod ?? this.honitbaKod,
    honitbaNazev: honitbaNazev ?? this.honitbaNazev,
    role: role ?? this.role,
    jmeno: jmeno.present ? jmeno.value : this.jmeno,
    organizace: organizace.present ? organizace.value : this.organizace,
    telefon: telefon.present ? telefon.value : this.telefon,
    email: email.present ? email.value : this.email,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
    zNli: zNli ?? this.zNli,
  );
  KontaktHonitby copyWithCompanion(KontaktyHonitebCompanion data) {
    return KontaktHonitby(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      honitbaKod: data.honitbaKod.present
          ? data.honitbaKod.value
          : this.honitbaKod,
      honitbaNazev: data.honitbaNazev.present
          ? data.honitbaNazev.value
          : this.honitbaNazev,
      role: data.role.present ? data.role.value : this.role,
      jmeno: data.jmeno.present ? data.jmeno.value : this.jmeno,
      organizace: data.organizace.present
          ? data.organizace.value
          : this.organizace,
      telefon: data.telefon.present ? data.telefon.value : this.telefon,
      email: data.email.present ? data.email.value : this.email,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
      zNli: data.zNli.present ? data.zNli.value : this.zNli,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KontaktHonitby(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaKod: $honitbaKod, ')
          ..write('honitbaNazev: $honitbaNazev, ')
          ..write('role: $role, ')
          ..write('jmeno: $jmeno, ')
          ..write('organizace: $organizace, ')
          ..write('telefon: $telefon, ')
          ..write('email: $email, ')
          ..write('poznamka: $poznamka, ')
          ..write('zNli: $zNli')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    honitbaKod,
    honitbaNazev,
    role,
    jmeno,
    organizace,
    telefon,
    email,
    poznamka,
    zNli,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KontaktHonitby &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.honitbaKod == this.honitbaKod &&
          other.honitbaNazev == this.honitbaNazev &&
          other.role == this.role &&
          other.jmeno == this.jmeno &&
          other.organizace == this.organizace &&
          other.telefon == this.telefon &&
          other.email == this.email &&
          other.poznamka == this.poznamka &&
          other.zNli == this.zNli);
}

class KontaktyHonitebCompanion extends UpdateCompanion<KontaktHonitby> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<String> honitbaKod;
  final Value<String> honitbaNazev;
  final Value<RoleKontaktu> role;
  final Value<String?> jmeno;
  final Value<String?> organizace;
  final Value<String?> telefon;
  final Value<String?> email;
  final Value<String?> poznamka;
  final Value<bool> zNli;
  const KontaktyHonitebCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.honitbaKod = const Value.absent(),
    this.honitbaNazev = const Value.absent(),
    this.role = const Value.absent(),
    this.jmeno = const Value.absent(),
    this.organizace = const Value.absent(),
    this.telefon = const Value.absent(),
    this.email = const Value.absent(),
    this.poznamka = const Value.absent(),
    this.zNli = const Value.absent(),
  });
  KontaktyHonitebCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required String honitbaKod,
    required String honitbaNazev,
    required RoleKontaktu role,
    this.jmeno = const Value.absent(),
    this.organizace = const Value.absent(),
    this.telefon = const Value.absent(),
    this.email = const Value.absent(),
    this.poznamka = const Value.absent(),
    this.zNli = const Value.absent(),
  }) : honitbaKod = Value(honitbaKod),
       honitbaNazev = Value(honitbaNazev),
       role = Value(role);
  static Insertable<KontaktHonitby> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<String>? honitbaKod,
    Expression<String>? honitbaNazev,
    Expression<String>? role,
    Expression<String>? jmeno,
    Expression<String>? organizace,
    Expression<String>? telefon,
    Expression<String>? email,
    Expression<String>? poznamka,
    Expression<bool>? zNli,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (honitbaKod != null) 'honitba_kod': honitbaKod,
      if (honitbaNazev != null) 'honitba_nazev': honitbaNazev,
      if (role != null) 'role': role,
      if (jmeno != null) 'jmeno': jmeno,
      if (organizace != null) 'organizace': organizace,
      if (telefon != null) 'telefon': telefon,
      if (email != null) 'email': email,
      if (poznamka != null) 'poznamka': poznamka,
      if (zNli != null) 'z_nli': zNli,
    });
  }

  KontaktyHonitebCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<String>? honitbaKod,
    Value<String>? honitbaNazev,
    Value<RoleKontaktu>? role,
    Value<String?>? jmeno,
    Value<String?>? organizace,
    Value<String?>? telefon,
    Value<String?>? email,
    Value<String?>? poznamka,
    Value<bool>? zNli,
  }) {
    return KontaktyHonitebCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      honitbaKod: honitbaKod ?? this.honitbaKod,
      honitbaNazev: honitbaNazev ?? this.honitbaNazev,
      role: role ?? this.role,
      jmeno: jmeno ?? this.jmeno,
      organizace: organizace ?? this.organizace,
      telefon: telefon ?? this.telefon,
      email: email ?? this.email,
      poznamka: poznamka ?? this.poznamka,
      zNli: zNli ?? this.zNli,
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
    if (honitbaKod.present) {
      map['honitba_kod'] = Variable<String>(honitbaKod.value);
    }
    if (honitbaNazev.present) {
      map['honitba_nazev'] = Variable<String>(honitbaNazev.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $KontaktyHonitebTable.$converterrole.toSql(role.value),
      );
    }
    if (jmeno.present) {
      map['jmeno'] = Variable<String>(jmeno.value);
    }
    if (organizace.present) {
      map['organizace'] = Variable<String>(organizace.value);
    }
    if (telefon.present) {
      map['telefon'] = Variable<String>(telefon.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    if (zNli.present) {
      map['z_nli'] = Variable<bool>(zNli.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KontaktyHonitebCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('honitbaKod: $honitbaKod, ')
          ..write('honitbaNazev: $honitbaNazev, ')
          ..write('role: $role, ')
          ..write('jmeno: $jmeno, ')
          ..write('organizace: $organizace, ')
          ..write('telefon: $telefon, ')
          ..write('email: $email, ')
          ..write('poznamka: $poznamka, ')
          ..write('zNli: $zNli')
          ..write(')'))
        .toString();
  }
}

class $TeritoriaTabulkaTable extends TeritoriaTabulka
    with TableInfo<$TeritoriaTabulkaTable, Teritorium> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeritoriaTabulkaTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _druhMeta = const VerificationMeta('druh');
  @override
  late final GeneratedColumn<String> druh = GeneratedColumn<String>(
    'druh',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ObdobiTeritoria, String> obdobi =
      GeneratedColumn<String>(
        'obdobi',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ObdobiTeritoria.celorocne.name),
      ).withConverter<ObdobiTeritoria>($TeritoriaTabulkaTable.$converterobdobi);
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
    druh,
    obdobi,
    polygonGeojson,
    poznamka,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'teritoria';
  @override
  VerificationContext validateIntegrity(
    Insertable<Teritorium> instance, {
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
    if (data.containsKey('druh')) {
      context.handle(
        _druhMeta,
        druh.isAcceptableOrUnknown(data['druh']!, _druhMeta),
      );
    } else if (isInserting) {
      context.missing(_druhMeta);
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
  Teritorium map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Teritorium(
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
      druh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}druh'],
      )!,
      obdobi: $TeritoriaTabulkaTable.$converterobdobi.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}obdobi'],
        )!,
      ),
      polygonGeojson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}polygon_geojson'],
      )!,
      poznamka: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poznamka'],
      ),
    );
  }

  @override
  $TeritoriaTabulkaTable createAlias(String alias) {
    return $TeritoriaTabulkaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ObdobiTeritoria, String, String> $converterobdobi =
      const EnumNameConverter<ObdobiTeritoria>(ObdobiTeritoria.values);
}

class Teritorium extends DataClass implements Insertable<Teritorium> {
  final DateTime vytvoreno;
  final DateTime zmeneno;
  final int id;

  /// Druh stejným názvem jako u úlovku a dob lovu (`dobyLovu`).
  final String druh;
  final ObdobiTeritoria obdobi;

  /// Obvod jako GeoJSON (Polygon, WGS 84).
  final String polygonGeojson;
  final String? poznamka;
  const Teritorium({
    required this.vytvoreno,
    required this.zmeneno,
    required this.id,
    required this.druh,
    required this.obdobi,
    required this.polygonGeojson,
    this.poznamka,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vytvoreno'] = Variable<DateTime>(vytvoreno);
    map['zmeneno'] = Variable<DateTime>(zmeneno);
    map['id'] = Variable<int>(id);
    map['druh'] = Variable<String>(druh);
    {
      map['obdobi'] = Variable<String>(
        $TeritoriaTabulkaTable.$converterobdobi.toSql(obdobi),
      );
    }
    map['polygon_geojson'] = Variable<String>(polygonGeojson);
    if (!nullToAbsent || poznamka != null) {
      map['poznamka'] = Variable<String>(poznamka);
    }
    return map;
  }

  TeritoriaTabulkaCompanion toCompanion(bool nullToAbsent) {
    return TeritoriaTabulkaCompanion(
      vytvoreno: Value(vytvoreno),
      zmeneno: Value(zmeneno),
      id: Value(id),
      druh: Value(druh),
      obdobi: Value(obdobi),
      polygonGeojson: Value(polygonGeojson),
      poznamka: poznamka == null && nullToAbsent
          ? const Value.absent()
          : Value(poznamka),
    );
  }

  factory Teritorium.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Teritorium(
      vytvoreno: serializer.fromJson<DateTime>(json['vytvoreno']),
      zmeneno: serializer.fromJson<DateTime>(json['zmeneno']),
      id: serializer.fromJson<int>(json['id']),
      druh: serializer.fromJson<String>(json['druh']),
      obdobi: $TeritoriaTabulkaTable.$converterobdobi.fromJson(
        serializer.fromJson<String>(json['obdobi']),
      ),
      polygonGeojson: serializer.fromJson<String>(json['polygonGeojson']),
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
      'druh': serializer.toJson<String>(druh),
      'obdobi': serializer.toJson<String>(
        $TeritoriaTabulkaTable.$converterobdobi.toJson(obdobi),
      ),
      'polygonGeojson': serializer.toJson<String>(polygonGeojson),
      'poznamka': serializer.toJson<String?>(poznamka),
    };
  }

  Teritorium copyWith({
    DateTime? vytvoreno,
    DateTime? zmeneno,
    int? id,
    String? druh,
    ObdobiTeritoria? obdobi,
    String? polygonGeojson,
    Value<String?> poznamka = const Value.absent(),
  }) => Teritorium(
    vytvoreno: vytvoreno ?? this.vytvoreno,
    zmeneno: zmeneno ?? this.zmeneno,
    id: id ?? this.id,
    druh: druh ?? this.druh,
    obdobi: obdobi ?? this.obdobi,
    polygonGeojson: polygonGeojson ?? this.polygonGeojson,
    poznamka: poznamka.present ? poznamka.value : this.poznamka,
  );
  Teritorium copyWithCompanion(TeritoriaTabulkaCompanion data) {
    return Teritorium(
      vytvoreno: data.vytvoreno.present ? data.vytvoreno.value : this.vytvoreno,
      zmeneno: data.zmeneno.present ? data.zmeneno.value : this.zmeneno,
      id: data.id.present ? data.id.value : this.id,
      druh: data.druh.present ? data.druh.value : this.druh,
      obdobi: data.obdobi.present ? data.obdobi.value : this.obdobi,
      polygonGeojson: data.polygonGeojson.present
          ? data.polygonGeojson.value
          : this.polygonGeojson,
      poznamka: data.poznamka.present ? data.poznamka.value : this.poznamka,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Teritorium(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('druh: $druh, ')
          ..write('obdobi: $obdobi, ')
          ..write('polygonGeojson: $polygonGeojson, ')
          ..write('poznamka: $poznamka')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vytvoreno,
    zmeneno,
    id,
    druh,
    obdobi,
    polygonGeojson,
    poznamka,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Teritorium &&
          other.vytvoreno == this.vytvoreno &&
          other.zmeneno == this.zmeneno &&
          other.id == this.id &&
          other.druh == this.druh &&
          other.obdobi == this.obdobi &&
          other.polygonGeojson == this.polygonGeojson &&
          other.poznamka == this.poznamka);
}

class TeritoriaTabulkaCompanion extends UpdateCompanion<Teritorium> {
  final Value<DateTime> vytvoreno;
  final Value<DateTime> zmeneno;
  final Value<int> id;
  final Value<String> druh;
  final Value<ObdobiTeritoria> obdobi;
  final Value<String> polygonGeojson;
  final Value<String?> poznamka;
  const TeritoriaTabulkaCompanion({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    this.druh = const Value.absent(),
    this.obdobi = const Value.absent(),
    this.polygonGeojson = const Value.absent(),
    this.poznamka = const Value.absent(),
  });
  TeritoriaTabulkaCompanion.insert({
    this.vytvoreno = const Value.absent(),
    this.zmeneno = const Value.absent(),
    this.id = const Value.absent(),
    required String druh,
    this.obdobi = const Value.absent(),
    required String polygonGeojson,
    this.poznamka = const Value.absent(),
  }) : druh = Value(druh),
       polygonGeojson = Value(polygonGeojson);
  static Insertable<Teritorium> custom({
    Expression<DateTime>? vytvoreno,
    Expression<DateTime>? zmeneno,
    Expression<int>? id,
    Expression<String>? druh,
    Expression<String>? obdobi,
    Expression<String>? polygonGeojson,
    Expression<String>? poznamka,
  }) {
    return RawValuesInsertable({
      if (vytvoreno != null) 'vytvoreno': vytvoreno,
      if (zmeneno != null) 'zmeneno': zmeneno,
      if (id != null) 'id': id,
      if (druh != null) 'druh': druh,
      if (obdobi != null) 'obdobi': obdobi,
      if (polygonGeojson != null) 'polygon_geojson': polygonGeojson,
      if (poznamka != null) 'poznamka': poznamka,
    });
  }

  TeritoriaTabulkaCompanion copyWith({
    Value<DateTime>? vytvoreno,
    Value<DateTime>? zmeneno,
    Value<int>? id,
    Value<String>? druh,
    Value<ObdobiTeritoria>? obdobi,
    Value<String>? polygonGeojson,
    Value<String?>? poznamka,
  }) {
    return TeritoriaTabulkaCompanion(
      vytvoreno: vytvoreno ?? this.vytvoreno,
      zmeneno: zmeneno ?? this.zmeneno,
      id: id ?? this.id,
      druh: druh ?? this.druh,
      obdobi: obdobi ?? this.obdobi,
      polygonGeojson: polygonGeojson ?? this.polygonGeojson,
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
    if (druh.present) {
      map['druh'] = Variable<String>(druh.value);
    }
    if (obdobi.present) {
      map['obdobi'] = Variable<String>(
        $TeritoriaTabulkaTable.$converterobdobi.toSql(obdobi.value),
      );
    }
    if (polygonGeojson.present) {
      map['polygon_geojson'] = Variable<String>(polygonGeojson.value);
    }
    if (poznamka.present) {
      map['poznamka'] = Variable<String>(poznamka.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeritoriaTabulkaCompanion(')
          ..write('vytvoreno: $vytvoreno, ')
          ..write('zmeneno: $zmeneno, ')
          ..write('id: $id, ')
          ..write('druh: $druh, ')
          ..write('obdobi: $obdobi, ')
          ..write('polygonGeojson: $polygonGeojson, ')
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
  late final $PlombyTable plomby = $PlombyTable(this);
  late final $UlovkyTable ulovky = $UlovkyTable(this);
  late final $VysetreniTabulkaTable vysetreniTabulka = $VysetreniTabulkaTable(
    this,
  );
  late final $NalozeniTabulkaTable nalozeniTabulka = $NalozeniTabulkaTable(
    this,
  );
  late final $DokladyTable doklady = $DokladyTable(this);
  late final $PlanLovuTabulkaTable planLovuTabulka = $PlanLovuTabulkaTable(
    this,
  );
  late final $KontaktyHonitebTable kontaktyHoniteb = $KontaktyHonitebTable(
    this,
  );
  late final $TeritoriaTabulkaTable teritoriaTabulka = $TeritoriaTabulkaTable(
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
    plomby,
    ulovky,
    vysetreniTabulka,
    nalozeniTabulka,
    doklady,
    planLovuTabulka,
    kontaktyHoniteb,
    teritoriaTabulka,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'honitby',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ulovky', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plomby',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ulovky', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ulovky',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('vysetreni', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ulovky',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('nalozeni', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'honitby',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_lovu', kind: UpdateKind.delete)],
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
  Value<String?> uzivatelNazev,
  Value<String?> uzivatelAdresa,
  Value<String?> uzivatelPsc,
  Value<String?> uzivatelIc,
  Value<String?> uzivatelDic,
  Value<String?> uzivatelTelefon,
  Value<String?> uzivatelEmail,
  Value<String?> okres,
  Value<int?> barva,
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
  Value<String?> uzivatelNazev,
  Value<String?> uzivatelAdresa,
  Value<String?> uzivatelPsc,
  Value<String?> uzivatelIc,
  Value<String?> uzivatelDic,
  Value<String?> uzivatelTelefon,
  Value<String?> uzivatelEmail,
  Value<String?> okres,
  Value<int?> barva,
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

  static MultiTypedResultKey<$UlovkyTable, List<Ulovek>> _ulovkyRefsTable(
    _$Databaze db,
  ) => MultiTypedResultKey.fromTable(
    db.ulovky,
    aliasName: 'honitby__id__ulovky__honitba_id',
  );

  $$UlovkyTableProcessedTableManager get ulovkyRefs {
    final manager = $$UlovkyTableTableManager(
      $_db,
      $_db.ulovky,
    ).filter((f) => f.honitbaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ulovkyRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanLovuTabulkaTable, List<PolozkaPlanuLovu>>
  _planLovuTabulkaRefsTable(_$Databaze db) => MultiTypedResultKey.fromTable(
    db.planLovuTabulka,
    aliasName: 'honitby__id__plan_lovu__honitba_id',
  );

  $$PlanLovuTabulkaTableProcessedTableManager get planLovuTabulkaRefs {
    final manager = $$PlanLovuTabulkaTableTableManager(
      $_db,
      $_db.planLovuTabulka,
    ).filter((f) => f.honitbaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planLovuTabulkaRefsTable($_db),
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

  ColumnFilters<String> get uzivatelNazev => $composableBuilder(
    column: $table.uzivatelNazev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uzivatelAdresa => $composableBuilder(
    column: $table.uzivatelAdresa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uzivatelPsc => $composableBuilder(
    column: $table.uzivatelPsc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uzivatelIc => $composableBuilder(
    column: $table.uzivatelIc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uzivatelDic => $composableBuilder(
    column: $table.uzivatelDic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uzivatelTelefon => $composableBuilder(
    column: $table.uzivatelTelefon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uzivatelEmail => $composableBuilder(
    column: $table.uzivatelEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get okres => $composableBuilder(
    column: $table.okres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get barva => $composableBuilder(
    column: $table.barva,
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

  Expression<bool> ulovkyRefs(
    Expression<bool> Function($$UlovkyTableFilterComposer f) f,
  ) {
    final $$UlovkyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.honitbaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableFilterComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planLovuTabulkaRefs(
    Expression<bool> Function($$PlanLovuTabulkaTableFilterComposer f) f,
  ) {
    final $$PlanLovuTabulkaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planLovuTabulka,
      getReferencedColumn: (t) => t.honitbaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanLovuTabulkaTableFilterComposer(
            $db: $db,
            $table: $db.planLovuTabulka,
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

  ColumnOrderings<String> get uzivatelNazev => $composableBuilder(
    column: $table.uzivatelNazev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uzivatelAdresa => $composableBuilder(
    column: $table.uzivatelAdresa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uzivatelPsc => $composableBuilder(
    column: $table.uzivatelPsc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uzivatelIc => $composableBuilder(
    column: $table.uzivatelIc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uzivatelDic => $composableBuilder(
    column: $table.uzivatelDic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uzivatelTelefon => $composableBuilder(
    column: $table.uzivatelTelefon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uzivatelEmail => $composableBuilder(
    column: $table.uzivatelEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get okres => $composableBuilder(
    column: $table.okres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get barva => $composableBuilder(
    column: $table.barva,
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

  GeneratedColumn<String> get uzivatelNazev => $composableBuilder(
    column: $table.uzivatelNazev,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uzivatelAdresa => $composableBuilder(
    column: $table.uzivatelAdresa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uzivatelPsc => $composableBuilder(
    column: $table.uzivatelPsc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uzivatelIc => $composableBuilder(
    column: $table.uzivatelIc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uzivatelDic => $composableBuilder(
    column: $table.uzivatelDic,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uzivatelTelefon => $composableBuilder(
    column: $table.uzivatelTelefon,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uzivatelEmail => $composableBuilder(
    column: $table.uzivatelEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get okres =>
      $composableBuilder(column: $table.okres, builder: (column) => column);

  GeneratedColumn<int> get barva =>
      $composableBuilder(column: $table.barva, builder: (column) => column);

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

  Expression<T> ulovkyRefs<T extends Object>(
    Expression<T> Function($$UlovkyTableAnnotationComposer a) f,
  ) {
    final $$UlovkyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.honitbaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableAnnotationComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planLovuTabulkaRefs<T extends Object>(
    Expression<T> Function($$PlanLovuTabulkaTableAnnotationComposer a) f,
  ) {
    final $$PlanLovuTabulkaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planLovuTabulka,
      getReferencedColumn: (t) => t.honitbaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanLovuTabulkaTableAnnotationComposer(
            $db: $db,
            $table: $db.planLovuTabulka,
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
          PrefetchHooks Function({
            bool zonyRefs,
            bool zarizeniTabulkaRefs,
            bool ulovkyRefs,
            bool planLovuTabulkaRefs,
          })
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
                Value<String?> uzivatelNazev = const Value.absent(),
                Value<String?> uzivatelAdresa = const Value.absent(),
                Value<String?> uzivatelPsc = const Value.absent(),
                Value<String?> uzivatelIc = const Value.absent(),
                Value<String?> uzivatelDic = const Value.absent(),
                Value<String?> uzivatelTelefon = const Value.absent(),
                Value<String?> uzivatelEmail = const Value.absent(),
                Value<String?> okres = const Value.absent(),
                Value<int?> barva = const Value.absent(),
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
                uzivatelNazev: uzivatelNazev,
                uzivatelAdresa: uzivatelAdresa,
                uzivatelPsc: uzivatelPsc,
                uzivatelIc: uzivatelIc,
                uzivatelDic: uzivatelDic,
                uzivatelTelefon: uzivatelTelefon,
                uzivatelEmail: uzivatelEmail,
                okres: okres,
                barva: barva,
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
                Value<String?> uzivatelNazev = const Value.absent(),
                Value<String?> uzivatelAdresa = const Value.absent(),
                Value<String?> uzivatelPsc = const Value.absent(),
                Value<String?> uzivatelIc = const Value.absent(),
                Value<String?> uzivatelDic = const Value.absent(),
                Value<String?> uzivatelTelefon = const Value.absent(),
                Value<String?> uzivatelEmail = const Value.absent(),
                Value<String?> okres = const Value.absent(),
                Value<int?> barva = const Value.absent(),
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
                uzivatelNazev: uzivatelNazev,
                uzivatelAdresa: uzivatelAdresa,
                uzivatelPsc: uzivatelPsc,
                uzivatelIc: uzivatelIc,
                uzivatelDic: uzivatelDic,
                uzivatelTelefon: uzivatelTelefon,
                uzivatelEmail: uzivatelEmail,
                okres: okres,
                barva: barva,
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
              ({
                zonyRefs = false,
                zarizeniTabulkaRefs = false,
                ulovkyRefs = false,
                planLovuTabulkaRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (zonyRefs) db.zony,
                    if (zarizeniTabulkaRefs) db.zarizeniTabulka,
                    if (ulovkyRefs) db.ulovky,
                    if (planLovuTabulkaRefs) db.planLovuTabulka,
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
                      if (ulovkyRefs)
                        await $_getPrefetchedDataByColumns<
                          Honitba,
                          $HonitbyTable,
                          Ulovek,
                          $UlovkyTable
                        >(
                          currentTable: table,
                          referencedTable: $$HonitbyTableReferences
                              ._ulovkyRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HonitbyTableReferences(
                                db,
                                table,
                                p0,
                              ).ulovkyRefs,
                          currentColumn: 'id',
                          referencedColumn: 'honitba_id',
                          typedResults: items,
                        ),
                      if (planLovuTabulkaRefs)
                        await $_getPrefetchedDataByColumns<
                          Honitba,
                          $HonitbyTable,
                          PolozkaPlanuLovu,
                          $PlanLovuTabulkaTable
                        >(
                          currentTable: table,
                          referencedTable: $$HonitbyTableReferences
                              ._planLovuTabulkaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$HonitbyTableReferences(
                                db,
                                table,
                                p0,
                              ).planLovuTabulkaRefs,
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
      PrefetchHooks Function({
        bool zonyRefs,
        bool zarizeniTabulkaRefs,
        bool ulovkyRefs,
        bool planLovuTabulkaRefs,
      })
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
typedef $$PlombyTableCreateCompanionBuilder = PlombyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  Value<String?> serie,
  required String cislo,
  required int rok,
  Value<String?> druh,
  Value<StavPlomby> stav,
  Value<String?> poznamka,
});
typedef $$PlombyTableUpdateCompanionBuilder = PlombyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  Value<String?> serie,
  Value<String> cislo,
  Value<int> rok,
  Value<String?> druh,
  Value<StavPlomby> stav,
  Value<String?> poznamka,
});

final class $$PlombyTableReferences
    extends BaseReferences<_$Databaze, $PlombyTable, Plomba> {
  $$PlombyTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UlovkyTable, List<Ulovek>> _ulovkyRefsTable(
    _$Databaze db,
  ) => MultiTypedResultKey.fromTable(
    db.ulovky,
    aliasName: 'plomby__id__ulovky__plomba_id',
  );

  $$UlovkyTableProcessedTableManager get ulovkyRefs {
    final manager = $$UlovkyTableTableManager(
      $_db,
      $_db.ulovky,
    ).filter((f) => f.plombaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ulovkyRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlombyTableFilterComposer extends Composer<_$Databaze, $PlombyTable> {
  $$PlombyTableFilterComposer({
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

  ColumnFilters<String> get serie => $composableBuilder(
    column: $table.serie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cislo => $composableBuilder(
    column: $table.cislo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rok => $composableBuilder(
    column: $table.rok,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get druh => $composableBuilder(
    column: $table.druh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StavPlomby, StavPlomby, String> get stav =>
      $composableBuilder(
        column: $table.stav,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ulovkyRefs(
    Expression<bool> Function($$UlovkyTableFilterComposer f) f,
  ) {
    final $$UlovkyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.plombaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableFilterComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlombyTableOrderingComposer extends Composer<_$Databaze, $PlombyTable> {
  $$PlombyTableOrderingComposer({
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

  ColumnOrderings<String> get serie => $composableBuilder(
    column: $table.serie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cislo => $composableBuilder(
    column: $table.cislo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rok => $composableBuilder(
    column: $table.rok,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get druh => $composableBuilder(
    column: $table.druh,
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
}

class $$PlombyTableAnnotationComposer
    extends Composer<_$Databaze, $PlombyTable> {
  $$PlombyTableAnnotationComposer({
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

  GeneratedColumn<String> get serie =>
      $composableBuilder(column: $table.serie, builder: (column) => column);

  GeneratedColumn<String> get cislo =>
      $composableBuilder(column: $table.cislo, builder: (column) => column);

  GeneratedColumn<int> get rok =>
      $composableBuilder(column: $table.rok, builder: (column) => column);

  GeneratedColumn<String> get druh =>
      $composableBuilder(column: $table.druh, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StavPlomby, String> get stav =>
      $composableBuilder(column: $table.stav, builder: (column) => column);

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);

  Expression<T> ulovkyRefs<T extends Object>(
    Expression<T> Function($$UlovkyTableAnnotationComposer a) f,
  ) {
    final $$UlovkyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.plombaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableAnnotationComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlombyTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $PlombyTable,
          Plomba,
          $$PlombyTableFilterComposer,
          $$PlombyTableOrderingComposer,
          $$PlombyTableAnnotationComposer,
          $$PlombyTableCreateCompanionBuilder,
          $$PlombyTableUpdateCompanionBuilder,
          (Plomba, $$PlombyTableReferences),
          Plomba,
          PrefetchHooks Function({bool ulovkyRefs})
        > {
  $$PlombyTableTableManager(_$Databaze db, $PlombyTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlombyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlombyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlombyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String?> serie = const Value.absent(),
                Value<String> cislo = const Value.absent(),
                Value<int> rok = const Value.absent(),
                Value<String?> druh = const Value.absent(),
                Value<StavPlomby> stav = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => PlombyCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                serie: serie,
                cislo: cislo,
                rok: rok,
                druh: druh,
                stav: stav,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String?> serie = const Value.absent(),
                required String cislo,
                required int rok,
                Value<String?> druh = const Value.absent(),
                Value<StavPlomby> stav = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => PlombyCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                serie: serie,
                cislo: cislo,
                rok: rok,
                druh: druh,
                stav: stav,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlombyTable, Plomba>(table),
                  $$PlombyTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ulovkyRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ulovkyRefs) db.ulovky],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ulovkyRefs)
                    await $_getPrefetchedDataByColumns<
                      Plomba,
                      $PlombyTable,
                      Ulovek,
                      $UlovkyTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlombyTableReferences._ulovkyRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$PlombyTableReferences(db, table, p0).ulovkyRefs,
                      currentColumn: 'id',
                      referencedColumn: 'plomba_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlombyTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $PlombyTable,
      Plomba,
      $$PlombyTableFilterComposer,
      $$PlombyTableOrderingComposer,
      $$PlombyTableAnnotationComposer,
      $$PlombyTableCreateCompanionBuilder,
      $$PlombyTableUpdateCompanionBuilder,
      (Plomba, $$PlombyTableReferences),
      Plomba,
      PrefetchHooks Function({bool ulovkyRefs})
    >;
typedef $$UlovkyTableCreateCompanionBuilder = UlovkyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  Value<int?> honitbaId,
  required DateTime datum,
  required String druh,
  Value<String?> kategorie,
  Value<Pohlavi> pohlavi,
  Value<int?> vekovaTrida,
  Value<ZpusobUlovku> zpusob,
  Value<double?> hmotnostKg,
  Value<double?> lat,
  Value<double?> lon,
  Value<int?> plombaId,
  Value<String?> lovec,
  Value<String?> cisloPovolenky,
  Value<DateTime?> prohlidkaDatum,
  Value<String?> proskolenaOsoba,
  Value<String?> proskolenaOsobaCislo,
  Value<bool> riziko,
  Value<String?> poznamka,
});
typedef $$UlovkyTableUpdateCompanionBuilder = UlovkyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  Value<int?> honitbaId,
  Value<DateTime> datum,
  Value<String> druh,
  Value<String?> kategorie,
  Value<Pohlavi> pohlavi,
  Value<int?> vekovaTrida,
  Value<ZpusobUlovku> zpusob,
  Value<double?> hmotnostKg,
  Value<double?> lat,
  Value<double?> lon,
  Value<int?> plombaId,
  Value<String?> lovec,
  Value<String?> cisloPovolenky,
  Value<DateTime?> prohlidkaDatum,
  Value<String?> proskolenaOsoba,
  Value<String?> proskolenaOsobaCislo,
  Value<bool> riziko,
  Value<String?> poznamka,
});

final class $$UlovkyTableReferences
    extends BaseReferences<_$Databaze, $UlovkyTable, Ulovek> {
  $$UlovkyTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HonitbyTable _honitbaIdTable(_$Databaze db) =>
      db.honitby.createAlias('ulovky__honitba_id__honitby__id');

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

  static $PlombyTable _plombaIdTable(_$Databaze db) =>
      db.plomby.createAlias('ulovky__plomba_id__plomby__id');

  $$PlombyTableProcessedTableManager? get plombaId {
    final $_column = $_itemColumn<int>('plomba_id');
    if ($_column == null) return null;
    final manager = $$PlombyTableTableManager(
      $_db,
      $_db.plomby,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_plombaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$VysetreniTabulkaTable, List<Vysetreni>>
  _vysetreniTabulkaRefsTable(_$Databaze db) => MultiTypedResultKey.fromTable(
    db.vysetreniTabulka,
    aliasName: 'ulovky__id__vysetreni__ulovek_id',
  );

  $$VysetreniTabulkaTableProcessedTableManager get vysetreniTabulkaRefs {
    final manager = $$VysetreniTabulkaTableTableManager(
      $_db,
      $_db.vysetreniTabulka,
    ).filter((f) => f.ulovekId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _vysetreniTabulkaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NalozeniTabulkaTable, List<Nalozeni>>
  _nalozeniTabulkaRefsTable(_$Databaze db) => MultiTypedResultKey.fromTable(
    db.nalozeniTabulka,
    aliasName: 'ulovky__id__nalozeni__ulovek_id',
  );

  $$NalozeniTabulkaTableProcessedTableManager get nalozeniTabulkaRefs {
    final manager = $$NalozeniTabulkaTableTableManager(
      $_db,
      $_db.nalozeniTabulka,
    ).filter((f) => f.ulovekId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _nalozeniTabulkaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UlovkyTableFilterComposer extends Composer<_$Databaze, $UlovkyTable> {
  $$UlovkyTableFilterComposer({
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

  ColumnFilters<String> get druh => $composableBuilder(
    column: $table.druh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kategorie => $composableBuilder(
    column: $table.kategorie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Pohlavi, Pohlavi, String> get pohlavi =>
      $composableBuilder(
        column: $table.pohlavi,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get vekovaTrida => $composableBuilder(
    column: $table.vekovaTrida,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ZpusobUlovku, ZpusobUlovku, String>
  get zpusob => $composableBuilder(
    column: $table.zpusob,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get hmotnostKg => $composableBuilder(
    column: $table.hmotnostKg,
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

  ColumnFilters<String> get lovec => $composableBuilder(
    column: $table.lovec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cisloPovolenky => $composableBuilder(
    column: $table.cisloPovolenky,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get prohlidkaDatum => $composableBuilder(
    column: $table.prohlidkaDatum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proskolenaOsoba => $composableBuilder(
    column: $table.proskolenaOsoba,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proskolenaOsobaCislo => $composableBuilder(
    column: $table.proskolenaOsobaCislo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get riziko => $composableBuilder(
    column: $table.riziko,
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

  $$PlombyTableFilterComposer get plombaId {
    final $$PlombyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plombaId,
      referencedTable: $db.plomby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlombyTableFilterComposer(
            $db: $db,
            $table: $db.plomby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> vysetreniTabulkaRefs(
    Expression<bool> Function($$VysetreniTabulkaTableFilterComposer f) f,
  ) {
    final $$VysetreniTabulkaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vysetreniTabulka,
      getReferencedColumn: (t) => t.ulovekId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VysetreniTabulkaTableFilterComposer(
            $db: $db,
            $table: $db.vysetreniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> nalozeniTabulkaRefs(
    Expression<bool> Function($$NalozeniTabulkaTableFilterComposer f) f,
  ) {
    final $$NalozeniTabulkaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nalozeniTabulka,
      getReferencedColumn: (t) => t.ulovekId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NalozeniTabulkaTableFilterComposer(
            $db: $db,
            $table: $db.nalozeniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UlovkyTableOrderingComposer extends Composer<_$Databaze, $UlovkyTable> {
  $$UlovkyTableOrderingComposer({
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

  ColumnOrderings<String> get druh => $composableBuilder(
    column: $table.druh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kategorie => $composableBuilder(
    column: $table.kategorie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pohlavi => $composableBuilder(
    column: $table.pohlavi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vekovaTrida => $composableBuilder(
    column: $table.vekovaTrida,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zpusob => $composableBuilder(
    column: $table.zpusob,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hmotnostKg => $composableBuilder(
    column: $table.hmotnostKg,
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

  ColumnOrderings<String> get lovec => $composableBuilder(
    column: $table.lovec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cisloPovolenky => $composableBuilder(
    column: $table.cisloPovolenky,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get prohlidkaDatum => $composableBuilder(
    column: $table.prohlidkaDatum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proskolenaOsoba => $composableBuilder(
    column: $table.proskolenaOsoba,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proskolenaOsobaCislo => $composableBuilder(
    column: $table.proskolenaOsobaCislo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get riziko => $composableBuilder(
    column: $table.riziko,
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

  $$PlombyTableOrderingComposer get plombaId {
    final $$PlombyTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plombaId,
      referencedTable: $db.plomby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlombyTableOrderingComposer(
            $db: $db,
            $table: $db.plomby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UlovkyTableAnnotationComposer
    extends Composer<_$Databaze, $UlovkyTable> {
  $$UlovkyTableAnnotationComposer({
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

  GeneratedColumn<String> get druh =>
      $composableBuilder(column: $table.druh, builder: (column) => column);

  GeneratedColumn<String> get kategorie =>
      $composableBuilder(column: $table.kategorie, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Pohlavi, String> get pohlavi =>
      $composableBuilder(column: $table.pohlavi, builder: (column) => column);

  GeneratedColumn<int> get vekovaTrida => $composableBuilder(
    column: $table.vekovaTrida,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ZpusobUlovku, String> get zpusob =>
      $composableBuilder(column: $table.zpusob, builder: (column) => column);

  GeneratedColumn<double> get hmotnostKg => $composableBuilder(
    column: $table.hmotnostKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<String> get lovec =>
      $composableBuilder(column: $table.lovec, builder: (column) => column);

  GeneratedColumn<String> get cisloPovolenky => $composableBuilder(
    column: $table.cisloPovolenky,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get prohlidkaDatum => $composableBuilder(
    column: $table.prohlidkaDatum,
    builder: (column) => column,
  );

  GeneratedColumn<String> get proskolenaOsoba => $composableBuilder(
    column: $table.proskolenaOsoba,
    builder: (column) => column,
  );

  GeneratedColumn<String> get proskolenaOsobaCislo => $composableBuilder(
    column: $table.proskolenaOsobaCislo,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get riziko =>
      $composableBuilder(column: $table.riziko, builder: (column) => column);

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

  $$PlombyTableAnnotationComposer get plombaId {
    final $$PlombyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plombaId,
      referencedTable: $db.plomby,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlombyTableAnnotationComposer(
            $db: $db,
            $table: $db.plomby,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> vysetreniTabulkaRefs<T extends Object>(
    Expression<T> Function($$VysetreniTabulkaTableAnnotationComposer a) f,
  ) {
    final $$VysetreniTabulkaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vysetreniTabulka,
      getReferencedColumn: (t) => t.ulovekId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VysetreniTabulkaTableAnnotationComposer(
            $db: $db,
            $table: $db.vysetreniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> nalozeniTabulkaRefs<T extends Object>(
    Expression<T> Function($$NalozeniTabulkaTableAnnotationComposer a) f,
  ) {
    final $$NalozeniTabulkaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nalozeniTabulka,
      getReferencedColumn: (t) => t.ulovekId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NalozeniTabulkaTableAnnotationComposer(
            $db: $db,
            $table: $db.nalozeniTabulka,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UlovkyTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $UlovkyTable,
          Ulovek,
          $$UlovkyTableFilterComposer,
          $$UlovkyTableOrderingComposer,
          $$UlovkyTableAnnotationComposer,
          $$UlovkyTableCreateCompanionBuilder,
          $$UlovkyTableUpdateCompanionBuilder,
          (Ulovek, $$UlovkyTableReferences),
          Ulovek,
          PrefetchHooks Function({
            bool honitbaId,
            bool plombaId,
            bool vysetreniTabulkaRefs,
            bool nalozeniTabulkaRefs,
          })
        > {
  $$UlovkyTableTableManager(_$Databaze db, $UlovkyTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UlovkyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UlovkyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UlovkyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int?> honitbaId = const Value.absent(),
                Value<DateTime> datum = const Value.absent(),
                Value<String> druh = const Value.absent(),
                Value<String?> kategorie = const Value.absent(),
                Value<Pohlavi> pohlavi = const Value.absent(),
                Value<int?> vekovaTrida = const Value.absent(),
                Value<ZpusobUlovku> zpusob = const Value.absent(),
                Value<double?> hmotnostKg = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<int?> plombaId = const Value.absent(),
                Value<String?> lovec = const Value.absent(),
                Value<String?> cisloPovolenky = const Value.absent(),
                Value<DateTime?> prohlidkaDatum = const Value.absent(),
                Value<String?> proskolenaOsoba = const Value.absent(),
                Value<String?> proskolenaOsobaCislo = const Value.absent(),
                Value<bool> riziko = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => UlovkyCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaId: honitbaId,
                datum: datum,
                druh: druh,
                kategorie: kategorie,
                pohlavi: pohlavi,
                vekovaTrida: vekovaTrida,
                zpusob: zpusob,
                hmotnostKg: hmotnostKg,
                lat: lat,
                lon: lon,
                plombaId: plombaId,
                lovec: lovec,
                cisloPovolenky: cisloPovolenky,
                prohlidkaDatum: prohlidkaDatum,
                proskolenaOsoba: proskolenaOsoba,
                proskolenaOsobaCislo: proskolenaOsobaCislo,
                riziko: riziko,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int?> honitbaId = const Value.absent(),
                required DateTime datum,
                required String druh,
                Value<String?> kategorie = const Value.absent(),
                Value<Pohlavi> pohlavi = const Value.absent(),
                Value<int?> vekovaTrida = const Value.absent(),
                Value<ZpusobUlovku> zpusob = const Value.absent(),
                Value<double?> hmotnostKg = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<int?> plombaId = const Value.absent(),
                Value<String?> lovec = const Value.absent(),
                Value<String?> cisloPovolenky = const Value.absent(),
                Value<DateTime?> prohlidkaDatum = const Value.absent(),
                Value<String?> proskolenaOsoba = const Value.absent(),
                Value<String?> proskolenaOsobaCislo = const Value.absent(),
                Value<bool> riziko = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => UlovkyCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaId: honitbaId,
                datum: datum,
                druh: druh,
                kategorie: kategorie,
                pohlavi: pohlavi,
                vekovaTrida: vekovaTrida,
                zpusob: zpusob,
                hmotnostKg: hmotnostKg,
                lat: lat,
                lon: lon,
                plombaId: plombaId,
                lovec: lovec,
                cisloPovolenky: cisloPovolenky,
                prohlidkaDatum: prohlidkaDatum,
                proskolenaOsoba: proskolenaOsoba,
                proskolenaOsobaCislo: proskolenaOsobaCislo,
                riziko: riziko,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UlovkyTable, Ulovek>(table),
                  $$UlovkyTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                honitbaId = false,
                plombaId = false,
                vysetreniTabulkaRefs = false,
                nalozeniTabulkaRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (vysetreniTabulkaRefs) db.vysetreniTabulka,
                    if (nalozeniTabulkaRefs) db.nalozeniTabulka,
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
                            referencedTable: $$UlovkyTableReferences
                                ._honitbaIdTable(db),
                            referencedColumn: $$UlovkyTableReferences
                                ._honitbaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (plombaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.plombaId,
                            referencedTable: $$UlovkyTableReferences
                                ._plombaIdTable(db),
                            referencedColumn: $$UlovkyTableReferences
                                ._plombaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (vysetreniTabulkaRefs)
                        await $_getPrefetchedDataByColumns<
                          Ulovek,
                          $UlovkyTable,
                          Vysetreni,
                          $VysetreniTabulkaTable
                        >(
                          currentTable: table,
                          referencedTable: $$UlovkyTableReferences
                              ._vysetreniTabulkaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UlovkyTableReferences(
                                db,
                                table,
                                p0,
                              ).vysetreniTabulkaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'ulovek_id',
                          typedResults: items,
                        ),
                      if (nalozeniTabulkaRefs)
                        await $_getPrefetchedDataByColumns<
                          Ulovek,
                          $UlovkyTable,
                          Nalozeni,
                          $NalozeniTabulkaTable
                        >(
                          currentTable: table,
                          referencedTable: $$UlovkyTableReferences
                              ._nalozeniTabulkaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UlovkyTableReferences(
                                db,
                                table,
                                p0,
                              ).nalozeniTabulkaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'ulovek_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UlovkyTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $UlovkyTable,
      Ulovek,
      $$UlovkyTableFilterComposer,
      $$UlovkyTableOrderingComposer,
      $$UlovkyTableAnnotationComposer,
      $$UlovkyTableCreateCompanionBuilder,
      $$UlovkyTableUpdateCompanionBuilder,
      (Ulovek, $$UlovkyTableReferences),
      Ulovek,
      PrefetchHooks Function({
        bool honitbaId,
        bool plombaId,
        bool vysetreniTabulkaRefs,
        bool nalozeniTabulkaRefs,
      })
    >;
typedef $$VysetreniTabulkaTableCreateCompanionBuilder =
    VysetreniTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      required int ulovekId,
      required DateTime odebrano,
      Value<MetodaVysetreni> metoda,
      Value<String?> laborator,
      Value<String?> cisloProtokolu,
      Value<bool> pirko,
      Value<VysledekVysetreni> vysledek,
      Value<DateTime?> datumVysledku,
      Value<String?> protokolSoubor,
      Value<String?> poznamka,
    });
typedef $$VysetreniTabulkaTableUpdateCompanionBuilder =
    VysetreniTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      Value<int> ulovekId,
      Value<DateTime> odebrano,
      Value<MetodaVysetreni> metoda,
      Value<String?> laborator,
      Value<String?> cisloProtokolu,
      Value<bool> pirko,
      Value<VysledekVysetreni> vysledek,
      Value<DateTime?> datumVysledku,
      Value<String?> protokolSoubor,
      Value<String?> poznamka,
    });

final class $$VysetreniTabulkaTableReferences
    extends BaseReferences<_$Databaze, $VysetreniTabulkaTable, Vysetreni> {
  $$VysetreniTabulkaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UlovkyTable _ulovekIdTable(_$Databaze db) =>
      db.ulovky.createAlias('vysetreni__ulovek_id__ulovky__id');

  $$UlovkyTableProcessedTableManager get ulovekId {
    final $_column = $_itemColumn<int>('ulovek_id')!;

    final manager = $$UlovkyTableTableManager(
      $_db,
      $_db.ulovky,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ulovekIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VysetreniTabulkaTableFilterComposer
    extends Composer<_$Databaze, $VysetreniTabulkaTable> {
  $$VysetreniTabulkaTableFilterComposer({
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

  ColumnFilters<DateTime> get odebrano => $composableBuilder(
    column: $table.odebrano,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MetodaVysetreni, MetodaVysetreni, String>
  get metoda => $composableBuilder(
    column: $table.metoda,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get laborator => $composableBuilder(
    column: $table.laborator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cisloProtokolu => $composableBuilder(
    column: $table.cisloProtokolu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pirko => $composableBuilder(
    column: $table.pirko,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<VysledekVysetreni, VysledekVysetreni, String>
  get vysledek => $composableBuilder(
    column: $table.vysledek,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get datumVysledku => $composableBuilder(
    column: $table.datumVysledku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get protokolSoubor => $composableBuilder(
    column: $table.protokolSoubor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );

  $$UlovkyTableFilterComposer get ulovekId {
    final $$UlovkyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ulovekId,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableFilterComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VysetreniTabulkaTableOrderingComposer
    extends Composer<_$Databaze, $VysetreniTabulkaTable> {
  $$VysetreniTabulkaTableOrderingComposer({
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

  ColumnOrderings<DateTime> get odebrano => $composableBuilder(
    column: $table.odebrano,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metoda => $composableBuilder(
    column: $table.metoda,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get laborator => $composableBuilder(
    column: $table.laborator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cisloProtokolu => $composableBuilder(
    column: $table.cisloProtokolu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pirko => $composableBuilder(
    column: $table.pirko,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vysledek => $composableBuilder(
    column: $table.vysledek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get datumVysledku => $composableBuilder(
    column: $table.datumVysledku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protokolSoubor => $composableBuilder(
    column: $table.protokolSoubor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );

  $$UlovkyTableOrderingComposer get ulovekId {
    final $$UlovkyTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ulovekId,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableOrderingComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VysetreniTabulkaTableAnnotationComposer
    extends Composer<_$Databaze, $VysetreniTabulkaTable> {
  $$VysetreniTabulkaTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get odebrano =>
      $composableBuilder(column: $table.odebrano, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MetodaVysetreni, String> get metoda =>
      $composableBuilder(column: $table.metoda, builder: (column) => column);

  GeneratedColumn<String> get laborator =>
      $composableBuilder(column: $table.laborator, builder: (column) => column);

  GeneratedColumn<String> get cisloProtokolu => $composableBuilder(
    column: $table.cisloProtokolu,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pirko =>
      $composableBuilder(column: $table.pirko, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VysledekVysetreni, String> get vysledek =>
      $composableBuilder(column: $table.vysledek, builder: (column) => column);

  GeneratedColumn<DateTime> get datumVysledku => $composableBuilder(
    column: $table.datumVysledku,
    builder: (column) => column,
  );

  GeneratedColumn<String> get protokolSoubor => $composableBuilder(
    column: $table.protokolSoubor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);

  $$UlovkyTableAnnotationComposer get ulovekId {
    final $$UlovkyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ulovekId,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableAnnotationComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VysetreniTabulkaTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $VysetreniTabulkaTable,
          Vysetreni,
          $$VysetreniTabulkaTableFilterComposer,
          $$VysetreniTabulkaTableOrderingComposer,
          $$VysetreniTabulkaTableAnnotationComposer,
          $$VysetreniTabulkaTableCreateCompanionBuilder,
          $$VysetreniTabulkaTableUpdateCompanionBuilder,
          (Vysetreni, $$VysetreniTabulkaTableReferences),
          Vysetreni,
          PrefetchHooks Function({bool ulovekId})
        > {
  $$VysetreniTabulkaTableTableManager(
    _$Databaze db,
    $VysetreniTabulkaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VysetreniTabulkaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VysetreniTabulkaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VysetreniTabulkaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> ulovekId = const Value.absent(),
                Value<DateTime> odebrano = const Value.absent(),
                Value<MetodaVysetreni> metoda = const Value.absent(),
                Value<String?> laborator = const Value.absent(),
                Value<String?> cisloProtokolu = const Value.absent(),
                Value<bool> pirko = const Value.absent(),
                Value<VysledekVysetreni> vysledek = const Value.absent(),
                Value<DateTime?> datumVysledku = const Value.absent(),
                Value<String?> protokolSoubor = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => VysetreniTabulkaCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                ulovekId: ulovekId,
                odebrano: odebrano,
                metoda: metoda,
                laborator: laborator,
                cisloProtokolu: cisloProtokolu,
                pirko: pirko,
                vysledek: vysledek,
                datumVysledku: datumVysledku,
                protokolSoubor: protokolSoubor,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int ulovekId,
                required DateTime odebrano,
                Value<MetodaVysetreni> metoda = const Value.absent(),
                Value<String?> laborator = const Value.absent(),
                Value<String?> cisloProtokolu = const Value.absent(),
                Value<bool> pirko = const Value.absent(),
                Value<VysledekVysetreni> vysledek = const Value.absent(),
                Value<DateTime?> datumVysledku = const Value.absent(),
                Value<String?> protokolSoubor = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => VysetreniTabulkaCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                ulovekId: ulovekId,
                odebrano: odebrano,
                metoda: metoda,
                laborator: laborator,
                cisloProtokolu: cisloProtokolu,
                pirko: pirko,
                vysledek: vysledek,
                datumVysledku: datumVysledku,
                protokolSoubor: protokolSoubor,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VysetreniTabulkaTable, Vysetreni>(table),
                  $$VysetreniTabulkaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ulovekId = false}) {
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
                    if (ulovekId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ulovekId,
                        referencedTable: $$VysetreniTabulkaTableReferences
                            ._ulovekIdTable(db),
                        referencedColumn: $$VysetreniTabulkaTableReferences
                            ._ulovekIdTable(db)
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

typedef $$VysetreniTabulkaTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $VysetreniTabulkaTable,
      Vysetreni,
      $$VysetreniTabulkaTableFilterComposer,
      $$VysetreniTabulkaTableOrderingComposer,
      $$VysetreniTabulkaTableAnnotationComposer,
      $$VysetreniTabulkaTableCreateCompanionBuilder,
      $$VysetreniTabulkaTableUpdateCompanionBuilder,
      (Vysetreni, $$VysetreniTabulkaTableReferences),
      Vysetreni,
      PrefetchHooks Function({bool ulovekId})
    >;
typedef $$NalozeniTabulkaTableCreateCompanionBuilder =
    NalozeniTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      required int ulovekId,
      required TypNalozeni typ,
      Value<OdberatelVKuzi?> odberatelTyp,
      required DateTime datum,
      Value<String?> odberatel,
      Value<String?> odberatelAdresa,
      Value<double?> mnozstviKg,
      Value<double?> cenaKc,
      Value<String?> doklad,
      Value<String?> poznamka,
    });
typedef $$NalozeniTabulkaTableUpdateCompanionBuilder =
    NalozeniTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      Value<int> ulovekId,
      Value<TypNalozeni> typ,
      Value<OdberatelVKuzi?> odberatelTyp,
      Value<DateTime> datum,
      Value<String?> odberatel,
      Value<String?> odberatelAdresa,
      Value<double?> mnozstviKg,
      Value<double?> cenaKc,
      Value<String?> doklad,
      Value<String?> poznamka,
    });

final class $$NalozeniTabulkaTableReferences
    extends BaseReferences<_$Databaze, $NalozeniTabulkaTable, Nalozeni> {
  $$NalozeniTabulkaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UlovkyTable _ulovekIdTable(_$Databaze db) =>
      db.ulovky.createAlias('nalozeni__ulovek_id__ulovky__id');

  $$UlovkyTableProcessedTableManager get ulovekId {
    final $_column = $_itemColumn<int>('ulovek_id')!;

    final manager = $$UlovkyTableTableManager(
      $_db,
      $_db.ulovky,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ulovekIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NalozeniTabulkaTableFilterComposer
    extends Composer<_$Databaze, $NalozeniTabulkaTable> {
  $$NalozeniTabulkaTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TypNalozeni, TypNalozeni, String> get typ =>
      $composableBuilder(
        column: $table.typ,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<OdberatelVKuzi?, OdberatelVKuzi, String>
  get odberatelTyp => $composableBuilder(
    column: $table.odberatelTyp,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get datum => $composableBuilder(
    column: $table.datum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get odberatel => $composableBuilder(
    column: $table.odberatel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get odberatelAdresa => $composableBuilder(
    column: $table.odberatelAdresa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mnozstviKg => $composableBuilder(
    column: $table.mnozstviKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cenaKc => $composableBuilder(
    column: $table.cenaKc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doklad => $composableBuilder(
    column: $table.doklad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );

  $$UlovkyTableFilterComposer get ulovekId {
    final $$UlovkyTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ulovekId,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableFilterComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NalozeniTabulkaTableOrderingComposer
    extends Composer<_$Databaze, $NalozeniTabulkaTable> {
  $$NalozeniTabulkaTableOrderingComposer({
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

  ColumnOrderings<String> get odberatelTyp => $composableBuilder(
    column: $table.odberatelTyp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get datum => $composableBuilder(
    column: $table.datum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get odberatel => $composableBuilder(
    column: $table.odberatel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get odberatelAdresa => $composableBuilder(
    column: $table.odberatelAdresa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mnozstviKg => $composableBuilder(
    column: $table.mnozstviKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cenaKc => $composableBuilder(
    column: $table.cenaKc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doklad => $composableBuilder(
    column: $table.doklad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );

  $$UlovkyTableOrderingComposer get ulovekId {
    final $$UlovkyTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ulovekId,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableOrderingComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NalozeniTabulkaTableAnnotationComposer
    extends Composer<_$Databaze, $NalozeniTabulkaTable> {
  $$NalozeniTabulkaTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<TypNalozeni, String> get typ =>
      $composableBuilder(column: $table.typ, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OdberatelVKuzi?, String> get odberatelTyp =>
      $composableBuilder(
        column: $table.odberatelTyp,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get datum =>
      $composableBuilder(column: $table.datum, builder: (column) => column);

  GeneratedColumn<String> get odberatel =>
      $composableBuilder(column: $table.odberatel, builder: (column) => column);

  GeneratedColumn<String> get odberatelAdresa => $composableBuilder(
    column: $table.odberatelAdresa,
    builder: (column) => column,
  );

  GeneratedColumn<double> get mnozstviKg => $composableBuilder(
    column: $table.mnozstviKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cenaKc =>
      $composableBuilder(column: $table.cenaKc, builder: (column) => column);

  GeneratedColumn<String> get doklad =>
      $composableBuilder(column: $table.doklad, builder: (column) => column);

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);

  $$UlovkyTableAnnotationComposer get ulovekId {
    final $$UlovkyTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ulovekId,
      referencedTable: $db.ulovky,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UlovkyTableAnnotationComposer(
            $db: $db,
            $table: $db.ulovky,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NalozeniTabulkaTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $NalozeniTabulkaTable,
          Nalozeni,
          $$NalozeniTabulkaTableFilterComposer,
          $$NalozeniTabulkaTableOrderingComposer,
          $$NalozeniTabulkaTableAnnotationComposer,
          $$NalozeniTabulkaTableCreateCompanionBuilder,
          $$NalozeniTabulkaTableUpdateCompanionBuilder,
          (Nalozeni, $$NalozeniTabulkaTableReferences),
          Nalozeni,
          PrefetchHooks Function({bool ulovekId})
        > {
  $$NalozeniTabulkaTableTableManager(_$Databaze db, $NalozeniTabulkaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NalozeniTabulkaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NalozeniTabulkaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NalozeniTabulkaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> ulovekId = const Value.absent(),
                Value<TypNalozeni> typ = const Value.absent(),
                Value<OdberatelVKuzi?> odberatelTyp = const Value.absent(),
                Value<DateTime> datum = const Value.absent(),
                Value<String?> odberatel = const Value.absent(),
                Value<String?> odberatelAdresa = const Value.absent(),
                Value<double?> mnozstviKg = const Value.absent(),
                Value<double?> cenaKc = const Value.absent(),
                Value<String?> doklad = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => NalozeniTabulkaCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                ulovekId: ulovekId,
                typ: typ,
                odberatelTyp: odberatelTyp,
                datum: datum,
                odberatel: odberatel,
                odberatelAdresa: odberatelAdresa,
                mnozstviKg: mnozstviKg,
                cenaKc: cenaKc,
                doklad: doklad,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int ulovekId,
                required TypNalozeni typ,
                Value<OdberatelVKuzi?> odberatelTyp = const Value.absent(),
                required DateTime datum,
                Value<String?> odberatel = const Value.absent(),
                Value<String?> odberatelAdresa = const Value.absent(),
                Value<double?> mnozstviKg = const Value.absent(),
                Value<double?> cenaKc = const Value.absent(),
                Value<String?> doklad = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => NalozeniTabulkaCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                ulovekId: ulovekId,
                typ: typ,
                odberatelTyp: odberatelTyp,
                datum: datum,
                odberatel: odberatel,
                odberatelAdresa: odberatelAdresa,
                mnozstviKg: mnozstviKg,
                cenaKc: cenaKc,
                doklad: doklad,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NalozeniTabulkaTable, Nalozeni>(table),
                  $$NalozeniTabulkaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ulovekId = false}) {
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
                    if (ulovekId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ulovekId,
                        referencedTable: $$NalozeniTabulkaTableReferences
                            ._ulovekIdTable(db),
                        referencedColumn: $$NalozeniTabulkaTableReferences
                            ._ulovekIdTable(db)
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

typedef $$NalozeniTabulkaTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $NalozeniTabulkaTable,
      Nalozeni,
      $$NalozeniTabulkaTableFilterComposer,
      $$NalozeniTabulkaTableOrderingComposer,
      $$NalozeniTabulkaTableAnnotationComposer,
      $$NalozeniTabulkaTableCreateCompanionBuilder,
      $$NalozeniTabulkaTableUpdateCompanionBuilder,
      (Nalozeni, $$NalozeniTabulkaTableReferences),
      Nalozeni,
      PrefetchHooks Function({bool ulovekId})
    >;
typedef $$DokladyTableCreateCompanionBuilder = DokladyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  required TypDokladu typ,
  Value<String?> nazev,
  Value<String?> cislo,
  Value<String?> vydal,
  Value<DateTime?> platnostOd,
  Value<DateTime?> platnostDo,
  Value<String?> soubor,
  Value<String?> poznamka,
});
typedef $$DokladyTableUpdateCompanionBuilder = DokladyCompanion Function({
  Value<DateTime> vytvoreno,
  Value<DateTime> zmeneno,
  Value<int> id,
  Value<TypDokladu> typ,
  Value<String?> nazev,
  Value<String?> cislo,
  Value<String?> vydal,
  Value<DateTime?> platnostOd,
  Value<DateTime?> platnostDo,
  Value<String?> soubor,
  Value<String?> poznamka,
});

class $$DokladyTableFilterComposer extends Composer<_$Databaze, $DokladyTable> {
  $$DokladyTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TypDokladu, TypDokladu, String> get typ =>
      $composableBuilder(
        column: $table.typ,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get nazev => $composableBuilder(
    column: $table.nazev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cislo => $composableBuilder(
    column: $table.cislo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vydal => $composableBuilder(
    column: $table.vydal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get platnostOd => $composableBuilder(
    column: $table.platnostOd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get platnostDo => $composableBuilder(
    column: $table.platnostDo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get soubor => $composableBuilder(
    column: $table.soubor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DokladyTableOrderingComposer
    extends Composer<_$Databaze, $DokladyTable> {
  $$DokladyTableOrderingComposer({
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

  ColumnOrderings<String> get cislo => $composableBuilder(
    column: $table.cislo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vydal => $composableBuilder(
    column: $table.vydal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get platnostOd => $composableBuilder(
    column: $table.platnostOd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get platnostDo => $composableBuilder(
    column: $table.platnostDo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get soubor => $composableBuilder(
    column: $table.soubor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DokladyTableAnnotationComposer
    extends Composer<_$Databaze, $DokladyTable> {
  $$DokladyTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<TypDokladu, String> get typ =>
      $composableBuilder(column: $table.typ, builder: (column) => column);

  GeneratedColumn<String> get nazev =>
      $composableBuilder(column: $table.nazev, builder: (column) => column);

  GeneratedColumn<String> get cislo =>
      $composableBuilder(column: $table.cislo, builder: (column) => column);

  GeneratedColumn<String> get vydal =>
      $composableBuilder(column: $table.vydal, builder: (column) => column);

  GeneratedColumn<DateTime> get platnostOd => $composableBuilder(
    column: $table.platnostOd,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get platnostDo => $composableBuilder(
    column: $table.platnostDo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get soubor =>
      $composableBuilder(column: $table.soubor, builder: (column) => column);

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);
}

class $$DokladyTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $DokladyTable,
          Doklad,
          $$DokladyTableFilterComposer,
          $$DokladyTableOrderingComposer,
          $$DokladyTableAnnotationComposer,
          $$DokladyTableCreateCompanionBuilder,
          $$DokladyTableUpdateCompanionBuilder,
          (Doklad, BaseReferences<_$Databaze, $DokladyTable, Doklad>),
          Doklad,
          PrefetchHooks Function()
        > {
  $$DokladyTableTableManager(_$Databaze db, $DokladyTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DokladyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DokladyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DokladyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<TypDokladu> typ = const Value.absent(),
                Value<String?> nazev = const Value.absent(),
                Value<String?> cislo = const Value.absent(),
                Value<String?> vydal = const Value.absent(),
                Value<DateTime?> platnostOd = const Value.absent(),
                Value<DateTime?> platnostDo = const Value.absent(),
                Value<String?> soubor = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => DokladyCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                typ: typ,
                nazev: nazev,
                cislo: cislo,
                vydal: vydal,
                platnostOd: platnostOd,
                platnostDo: platnostDo,
                soubor: soubor,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required TypDokladu typ,
                Value<String?> nazev = const Value.absent(),
                Value<String?> cislo = const Value.absent(),
                Value<String?> vydal = const Value.absent(),
                Value<DateTime?> platnostOd = const Value.absent(),
                Value<DateTime?> platnostDo = const Value.absent(),
                Value<String?> soubor = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => DokladyCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                typ: typ,
                nazev: nazev,
                cislo: cislo,
                vydal: vydal,
                platnostOd: platnostOd,
                platnostDo: platnostDo,
                soubor: soubor,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DokladyTable, Doklad>(table),
                  BaseReferences<_$Databaze, $DokladyTable, Doklad>(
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

typedef $$DokladyTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $DokladyTable,
      Doklad,
      $$DokladyTableFilterComposer,
      $$DokladyTableOrderingComposer,
      $$DokladyTableAnnotationComposer,
      $$DokladyTableCreateCompanionBuilder,
      $$DokladyTableUpdateCompanionBuilder,
      (Doklad, BaseReferences<_$Databaze, $DokladyTable, Doklad>),
      Doklad,
      PrefetchHooks Function()
    >;
typedef $$PlanLovuTabulkaTableCreateCompanionBuilder =
    PlanLovuTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      required int honitbaId,
      required int sezona,
      required String druh,
      required String polozka,
      required int kusu,
    });
typedef $$PlanLovuTabulkaTableUpdateCompanionBuilder =
    PlanLovuTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      Value<int> honitbaId,
      Value<int> sezona,
      Value<String> druh,
      Value<String> polozka,
      Value<int> kusu,
    });

final class $$PlanLovuTabulkaTableReferences
    extends
        BaseReferences<_$Databaze, $PlanLovuTabulkaTable, PolozkaPlanuLovu> {
  $$PlanLovuTabulkaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HonitbyTable _honitbaIdTable(_$Databaze db) =>
      db.honitby.createAlias('plan_lovu__honitba_id__honitby__id');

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

class $$PlanLovuTabulkaTableFilterComposer
    extends Composer<_$Databaze, $PlanLovuTabulkaTable> {
  $$PlanLovuTabulkaTableFilterComposer({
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

  ColumnFilters<int> get sezona => $composableBuilder(
    column: $table.sezona,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get druh => $composableBuilder(
    column: $table.druh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get polozka => $composableBuilder(
    column: $table.polozka,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kusu => $composableBuilder(
    column: $table.kusu,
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

class $$PlanLovuTabulkaTableOrderingComposer
    extends Composer<_$Databaze, $PlanLovuTabulkaTable> {
  $$PlanLovuTabulkaTableOrderingComposer({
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

  ColumnOrderings<int> get sezona => $composableBuilder(
    column: $table.sezona,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get druh => $composableBuilder(
    column: $table.druh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polozka => $composableBuilder(
    column: $table.polozka,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kusu => $composableBuilder(
    column: $table.kusu,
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

class $$PlanLovuTabulkaTableAnnotationComposer
    extends Composer<_$Databaze, $PlanLovuTabulkaTable> {
  $$PlanLovuTabulkaTableAnnotationComposer({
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

  GeneratedColumn<int> get sezona =>
      $composableBuilder(column: $table.sezona, builder: (column) => column);

  GeneratedColumn<String> get druh =>
      $composableBuilder(column: $table.druh, builder: (column) => column);

  GeneratedColumn<String> get polozka =>
      $composableBuilder(column: $table.polozka, builder: (column) => column);

  GeneratedColumn<int> get kusu =>
      $composableBuilder(column: $table.kusu, builder: (column) => column);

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

class $$PlanLovuTabulkaTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $PlanLovuTabulkaTable,
          PolozkaPlanuLovu,
          $$PlanLovuTabulkaTableFilterComposer,
          $$PlanLovuTabulkaTableOrderingComposer,
          $$PlanLovuTabulkaTableAnnotationComposer,
          $$PlanLovuTabulkaTableCreateCompanionBuilder,
          $$PlanLovuTabulkaTableUpdateCompanionBuilder,
          (PolozkaPlanuLovu, $$PlanLovuTabulkaTableReferences),
          PolozkaPlanuLovu,
          PrefetchHooks Function({bool honitbaId})
        > {
  $$PlanLovuTabulkaTableTableManager(_$Databaze db, $PlanLovuTabulkaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanLovuTabulkaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanLovuTabulkaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanLovuTabulkaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> honitbaId = const Value.absent(),
                Value<int> sezona = const Value.absent(),
                Value<String> druh = const Value.absent(),
                Value<String> polozka = const Value.absent(),
                Value<int> kusu = const Value.absent(),
              }) => PlanLovuTabulkaCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaId: honitbaId,
                sezona: sezona,
                druh: druh,
                polozka: polozka,
                kusu: kusu,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int honitbaId,
                required int sezona,
                required String druh,
                required String polozka,
                required int kusu,
              }) => PlanLovuTabulkaCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaId: honitbaId,
                sezona: sezona,
                druh: druh,
                polozka: polozka,
                kusu: kusu,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanLovuTabulkaTable, PolozkaPlanuLovu>(table),
                  $$PlanLovuTabulkaTableReferences(db, table, e),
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
                        referencedTable: $$PlanLovuTabulkaTableReferences
                            ._honitbaIdTable(db),
                        referencedColumn: $$PlanLovuTabulkaTableReferences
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

typedef $$PlanLovuTabulkaTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $PlanLovuTabulkaTable,
      PolozkaPlanuLovu,
      $$PlanLovuTabulkaTableFilterComposer,
      $$PlanLovuTabulkaTableOrderingComposer,
      $$PlanLovuTabulkaTableAnnotationComposer,
      $$PlanLovuTabulkaTableCreateCompanionBuilder,
      $$PlanLovuTabulkaTableUpdateCompanionBuilder,
      (PolozkaPlanuLovu, $$PlanLovuTabulkaTableReferences),
      PolozkaPlanuLovu,
      PrefetchHooks Function({bool honitbaId})
    >;
typedef $$KontaktyHonitebTableCreateCompanionBuilder =
    KontaktyHonitebCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      required String honitbaKod,
      required String honitbaNazev,
      required RoleKontaktu role,
      Value<String?> jmeno,
      Value<String?> organizace,
      Value<String?> telefon,
      Value<String?> email,
      Value<String?> poznamka,
      Value<bool> zNli,
    });
typedef $$KontaktyHonitebTableUpdateCompanionBuilder =
    KontaktyHonitebCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      Value<String> honitbaKod,
      Value<String> honitbaNazev,
      Value<RoleKontaktu> role,
      Value<String?> jmeno,
      Value<String?> organizace,
      Value<String?> telefon,
      Value<String?> email,
      Value<String?> poznamka,
      Value<bool> zNli,
    });

class $$KontaktyHonitebTableFilterComposer
    extends Composer<_$Databaze, $KontaktyHonitebTable> {
  $$KontaktyHonitebTableFilterComposer({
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

  ColumnFilters<String> get honitbaKod => $composableBuilder(
    column: $table.honitbaKod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get honitbaNazev => $composableBuilder(
    column: $table.honitbaNazev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RoleKontaktu, RoleKontaktu, String> get role =>
      $composableBuilder(
        column: $table.role,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get jmeno => $composableBuilder(
    column: $table.jmeno,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organizace => $composableBuilder(
    column: $table.organizace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefon => $composableBuilder(
    column: $table.telefon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get zNli => $composableBuilder(
    column: $table.zNli,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KontaktyHonitebTableOrderingComposer
    extends Composer<_$Databaze, $KontaktyHonitebTable> {
  $$KontaktyHonitebTableOrderingComposer({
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

  ColumnOrderings<String> get honitbaKod => $composableBuilder(
    column: $table.honitbaKod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get honitbaNazev => $composableBuilder(
    column: $table.honitbaNazev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jmeno => $composableBuilder(
    column: $table.jmeno,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organizace => $composableBuilder(
    column: $table.organizace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefon => $composableBuilder(
    column: $table.telefon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get zNli => $composableBuilder(
    column: $table.zNli,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KontaktyHonitebTableAnnotationComposer
    extends Composer<_$Databaze, $KontaktyHonitebTable> {
  $$KontaktyHonitebTableAnnotationComposer({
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

  GeneratedColumn<String> get honitbaKod => $composableBuilder(
    column: $table.honitbaKod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get honitbaNazev => $composableBuilder(
    column: $table.honitbaNazev,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RoleKontaktu, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get jmeno =>
      $composableBuilder(column: $table.jmeno, builder: (column) => column);

  GeneratedColumn<String> get organizace => $composableBuilder(
    column: $table.organizace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get telefon =>
      $composableBuilder(column: $table.telefon, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);

  GeneratedColumn<bool> get zNli =>
      $composableBuilder(column: $table.zNli, builder: (column) => column);
}

class $$KontaktyHonitebTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $KontaktyHonitebTable,
          KontaktHonitby,
          $$KontaktyHonitebTableFilterComposer,
          $$KontaktyHonitebTableOrderingComposer,
          $$KontaktyHonitebTableAnnotationComposer,
          $$KontaktyHonitebTableCreateCompanionBuilder,
          $$KontaktyHonitebTableUpdateCompanionBuilder,
          (
            KontaktHonitby,
            BaseReferences<_$Databaze, $KontaktyHonitebTable, KontaktHonitby>,
          ),
          KontaktHonitby,
          PrefetchHooks Function()
        > {
  $$KontaktyHonitebTableTableManager(_$Databaze db, $KontaktyHonitebTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KontaktyHonitebTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KontaktyHonitebTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KontaktyHonitebTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> honitbaKod = const Value.absent(),
                Value<String> honitbaNazev = const Value.absent(),
                Value<RoleKontaktu> role = const Value.absent(),
                Value<String?> jmeno = const Value.absent(),
                Value<String?> organizace = const Value.absent(),
                Value<String?> telefon = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
                Value<bool> zNli = const Value.absent(),
              }) => KontaktyHonitebCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaKod: honitbaKod,
                honitbaNazev: honitbaNazev,
                role: role,
                jmeno: jmeno,
                organizace: organizace,
                telefon: telefon,
                email: email,
                poznamka: poznamka,
                zNli: zNli,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String honitbaKod,
                required String honitbaNazev,
                required RoleKontaktu role,
                Value<String?> jmeno = const Value.absent(),
                Value<String?> organizace = const Value.absent(),
                Value<String?> telefon = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
                Value<bool> zNli = const Value.absent(),
              }) => KontaktyHonitebCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                honitbaKod: honitbaKod,
                honitbaNazev: honitbaNazev,
                role: role,
                jmeno: jmeno,
                organizace: organizace,
                telefon: telefon,
                email: email,
                poznamka: poznamka,
                zNli: zNli,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KontaktyHonitebTable, KontaktHonitby>(table),
                  BaseReferences<
                    _$Databaze,
                    $KontaktyHonitebTable,
                    KontaktHonitby
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KontaktyHonitebTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $KontaktyHonitebTable,
      KontaktHonitby,
      $$KontaktyHonitebTableFilterComposer,
      $$KontaktyHonitebTableOrderingComposer,
      $$KontaktyHonitebTableAnnotationComposer,
      $$KontaktyHonitebTableCreateCompanionBuilder,
      $$KontaktyHonitebTableUpdateCompanionBuilder,
      (
        KontaktHonitby,
        BaseReferences<_$Databaze, $KontaktyHonitebTable, KontaktHonitby>,
      ),
      KontaktHonitby,
      PrefetchHooks Function()
    >;
typedef $$TeritoriaTabulkaTableCreateCompanionBuilder =
    TeritoriaTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      required String druh,
      Value<ObdobiTeritoria> obdobi,
      required String polygonGeojson,
      Value<String?> poznamka,
    });
typedef $$TeritoriaTabulkaTableUpdateCompanionBuilder =
    TeritoriaTabulkaCompanion Function({
      Value<DateTime> vytvoreno,
      Value<DateTime> zmeneno,
      Value<int> id,
      Value<String> druh,
      Value<ObdobiTeritoria> obdobi,
      Value<String> polygonGeojson,
      Value<String?> poznamka,
    });

class $$TeritoriaTabulkaTableFilterComposer
    extends Composer<_$Databaze, $TeritoriaTabulkaTable> {
  $$TeritoriaTabulkaTableFilterComposer({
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

  ColumnFilters<String> get druh => $composableBuilder(
    column: $table.druh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ObdobiTeritoria, ObdobiTeritoria, String>
  get obdobi => $composableBuilder(
    column: $table.obdobi,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get polygonGeojson => $composableBuilder(
    column: $table.polygonGeojson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TeritoriaTabulkaTableOrderingComposer
    extends Composer<_$Databaze, $TeritoriaTabulkaTable> {
  $$TeritoriaTabulkaTableOrderingComposer({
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

  ColumnOrderings<String> get druh => $composableBuilder(
    column: $table.druh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get obdobi => $composableBuilder(
    column: $table.obdobi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polygonGeojson => $composableBuilder(
    column: $table.polygonGeojson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poznamka => $composableBuilder(
    column: $table.poznamka,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TeritoriaTabulkaTableAnnotationComposer
    extends Composer<_$Databaze, $TeritoriaTabulkaTable> {
  $$TeritoriaTabulkaTableAnnotationComposer({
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

  GeneratedColumn<String> get druh =>
      $composableBuilder(column: $table.druh, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ObdobiTeritoria, String> get obdobi =>
      $composableBuilder(column: $table.obdobi, builder: (column) => column);

  GeneratedColumn<String> get polygonGeojson => $composableBuilder(
    column: $table.polygonGeojson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get poznamka =>
      $composableBuilder(column: $table.poznamka, builder: (column) => column);
}

class $$TeritoriaTabulkaTableTableManager
    extends
        RootTableManager<
          _$Databaze,
          $TeritoriaTabulkaTable,
          Teritorium,
          $$TeritoriaTabulkaTableFilterComposer,
          $$TeritoriaTabulkaTableOrderingComposer,
          $$TeritoriaTabulkaTableAnnotationComposer,
          $$TeritoriaTabulkaTableCreateCompanionBuilder,
          $$TeritoriaTabulkaTableUpdateCompanionBuilder,
          (
            Teritorium,
            BaseReferences<_$Databaze, $TeritoriaTabulkaTable, Teritorium>,
          ),
          Teritorium,
          PrefetchHooks Function()
        > {
  $$TeritoriaTabulkaTableTableManager(
    _$Databaze db,
    $TeritoriaTabulkaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeritoriaTabulkaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeritoriaTabulkaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeritoriaTabulkaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> druh = const Value.absent(),
                Value<ObdobiTeritoria> obdobi = const Value.absent(),
                Value<String> polygonGeojson = const Value.absent(),
                Value<String?> poznamka = const Value.absent(),
              }) => TeritoriaTabulkaCompanion(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                druh: druh,
                obdobi: obdobi,
                polygonGeojson: polygonGeojson,
                poznamka: poznamka,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> vytvoreno = const Value.absent(),
                Value<DateTime> zmeneno = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String druh,
                Value<ObdobiTeritoria> obdobi = const Value.absent(),
                required String polygonGeojson,
                Value<String?> poznamka = const Value.absent(),
              }) => TeritoriaTabulkaCompanion.insert(
                vytvoreno: vytvoreno,
                zmeneno: zmeneno,
                id: id,
                druh: druh,
                obdobi: obdobi,
                polygonGeojson: polygonGeojson,
                poznamka: poznamka,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeritoriaTabulkaTable, Teritorium>(table),
                  BaseReferences<
                    _$Databaze,
                    $TeritoriaTabulkaTable,
                    Teritorium
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TeritoriaTabulkaTableProcessedTableManager =
    ProcessedTableManager<
      _$Databaze,
      $TeritoriaTabulkaTable,
      Teritorium,
      $$TeritoriaTabulkaTableFilterComposer,
      $$TeritoriaTabulkaTableOrderingComposer,
      $$TeritoriaTabulkaTableAnnotationComposer,
      $$TeritoriaTabulkaTableCreateCompanionBuilder,
      $$TeritoriaTabulkaTableUpdateCompanionBuilder,
      (
        Teritorium,
        BaseReferences<_$Databaze, $TeritoriaTabulkaTable, Teritorium>,
      ),
      Teritorium,
      PrefetchHooks Function()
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
  $$PlombyTableTableManager get plomby =>
      $$PlombyTableTableManager(_db, _db.plomby);
  $$UlovkyTableTableManager get ulovky =>
      $$UlovkyTableTableManager(_db, _db.ulovky);
  $$VysetreniTabulkaTableTableManager get vysetreniTabulka =>
      $$VysetreniTabulkaTableTableManager(_db, _db.vysetreniTabulka);
  $$NalozeniTabulkaTableTableManager get nalozeniTabulka =>
      $$NalozeniTabulkaTableTableManager(_db, _db.nalozeniTabulka);
  $$DokladyTableTableManager get doklady =>
      $$DokladyTableTableManager(_db, _db.doklady);
  $$PlanLovuTabulkaTableTableManager get planLovuTabulka =>
      $$PlanLovuTabulkaTableTableManager(_db, _db.planLovuTabulka);
  $$KontaktyHonitebTableTableManager get kontaktyHoniteb =>
      $$KontaktyHonitebTableTableManager(_db, _db.kontaktyHoniteb);
  $$TeritoriaTabulkaTableTableManager get teritoriaTabulka =>
      $$TeritoriaTabulkaTableTableManager(_db, _db.teritoriaTabulka);
}
