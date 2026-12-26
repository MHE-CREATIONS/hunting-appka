/// Kontakty na uživatele a hospodáře honitby: řádek s voláním, blok pro
/// detail honitby a formulář.
///
/// Hlavní použití je dohledávka: podle § 43 zákona o myslivosti je nutné
/// uživatele cizí honitby vyrozumět předem, než do ní lovec vstoupí.
library;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/formaty.dart';
import '../../data/databaze.dart';
import '../../data/nli/nli_klient.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../../widgets/spolecne.dart';

const infoKontakty = InfoTlacitko(
  nadpis: 'Kontakty na honitby',
  texty: [
    'Než při dohledávce vstoupíte do cizí honitby, musíte předem vyrozumět jejího uživatele '
        '(§ 43 zákona č. 449/2001 Sb., o myslivosti).',
    'Kontaktní osobu uživatele zveřejňuje Národní lesnický institut. Neuvádí její funkci, údaj může být starší '
        'a u některých honiteb chybí. Mysliveckého hospodáře NLI nezveřejňuje, doplňte ho ručně.',
    'Uložené kontakty zůstávají jen v tomto telefonu a najdete je i bez dat.',
  ],
);

/// Otevře telefon, zprávy nebo e-mail. Hovor sám nevytočí, jen předvyplní číslo.
Future<void> _otevri(BuildContext context, Uri cil) async {
  final zprava = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(cil);
  } on Exception {
    // Tablet bez telefonu nebo e-mailové aplikace.
  }
  if (!ok) zprava.showSnackBar(SnackBar(content: Text('V telefonu není aplikace pro ${cil.path}.')));
}

/// Jeden kontakt: kdo to je a tlačítka zavolat, napsat zprávu nebo e-mail.
class RadekKontaktu extends StatelessWidget {
  const RadekKontaktu({
    super.key,
    required this.role,
    this.jmeno,
    this.organizace,
    this.telefon,
    this.email,
    this.poznamka,
    this.onTap,
  });

  RadekKontaktu.ulozeny(KontaktHonitby k, {super.key, this.onTap})
    : role = k.role,
      jmeno = k.jmeno,
      organizace = k.organizace,
      telefon = k.telefon,
      email = k.email,
      poznamka = k.poznamka;

  final RoleKontaktu role;
  final String? jmeno;
  final String? organizace;
  final String? telefon;
  final String? email;
  final String? poznamka;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final cislo = telefonniCislo(telefon);
    void napsatEmail() => _otevri(context, Uri(scheme: 'mailto', path: email));
    final nadpis = jmeno ?? organizace ?? role.nazev;
    final podrobnosti = [
      if (nadpis != role.nazev) role.nazev,
      if (organizace != null && organizace != nadpis) organizace!,
      // Text, který jako číslo přečíst nejde, se aspoň ukáže.
      if (cislo == null) ?telefon,
      ?poznamka,
    ];
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(role.ikona),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(nadpis, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      for (final p in podrobnosti)
                        Text(p, style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (cislo != null) ...[
                  // Velké tlačítko, ať se trefí i ve tmě a v rukavicích.
                  Expanded(
                    child: Tooltip(
                      message: 'Zavolat',
                      child: FilledButton.icon(
                        icon: const Icon(Icons.call),
                        label: FittedBox(child: Text(formatTelefon(telefon!))),
                        onPressed: () => _otevri(context, Uri(scheme: 'tel', path: cislo)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Napsat zprávu',
                    icon: const Icon(Icons.sms_outlined),
                    onPressed: () => _otevri(context, Uri(scheme: 'sms', path: cislo)),
                  ),
                ],
                if (email != null)
                  if (cislo != null)
                    IconButton(tooltip: 'Napsat e-mail', icon: const Icon(Icons.mail_outline), onPressed: napsatEmail)
                  else
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.mail_outline),
                        label: Text(email!, maxLines: 1, overflow: TextOverflow.ellipsis),
                        onPressed: napsatEmail,
                      ),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Stav dotazu na evidenci NLI, který blok kontaktů ukazuje.
enum StavEvidence { nacita, hotovo, chyba }

/// Kontakty jedné honitby: uložené v telefonu a k nim ten z evidence NLI.
class KontaktyHonitbySekce extends ConsumerWidget {
  const KontaktyHonitbySekce({
    super.key,
    required this.kod,
    required this.nazev,
    required this.stav,
    this.detail,
    required this.onZnovu,
  });

  final String kod;
  final String nazev;

  /// Null = NLI jsme se neptali.
  final StavEvidence? stav;

  /// Údaje z NLI, když už dorazily.
  final DetailHonitby? detail;
  final VoidCallback onZnovu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barvy = Theme.of(context).colorScheme;
    final ulozene = [...?ref.watch(kontaktyProvider).value?.where((k) => k.honitbaKod == kod)];
    final nli = detail?.kontakt;
    final cisloNli = telefonniCislo(nli?.telefon);
    // Co už je uložené, se podruhé neukazuje.
    final novyZNli =
        nli != null &&
        !ulozene.any((k) => cisloNli == null ? k.email == nli.email : telefonniCislo(k.telefon) == cisloNli);
    final organizace = detail?.uzivatel?.nazev;
    final tlumene = TextStyle(color: barvy.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const NadpisSekce('Kontakty', akce: infoKontakty),
        if (ulozene.isNotEmpty || novyZNli)
          SkupinaKarta(
            children: [
              for (final k in ulozene) RadekKontaktu.ulozeny(k, onTap: () => upravKontakt(context, kontakt: k)),
              if (novyZNli)
                RadekKontaktu(
                  role: RoleKontaktu.uzivatel,
                  jmeno: nli.jmeno,
                  organizace: organizace,
                  telefon: nli.telefon,
                  email: nli.email,
                ),
            ],
          ),
        if (stav == StavEvidence.nacita)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 12),
                Expanded(child: Text('Hledám kontakt v evidenci NLI…', style: tlumene)),
              ],
            ),
          )
        else if (stav == StavEvidence.chyba)
          Row(
            children: [
              Expanded(child: Text('Evidence NLI teď neodpovídá.', style: tlumene)),
              TextButton(onPressed: onZnovu, child: const Text('Zkusit znovu')),
            ],
          )
        else if (stav == StavEvidence.hotovo && nli == null && ulozene.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text([?organizace, 'Telefon v evidenci NLI není.'].join('\n'), style: tlumene),
          ),
        Wrap(
          spacing: 8,
          children: [
            if (novyZNli)
              TextButton.icon(
                icon: const Icon(Icons.save_alt),
                label: const Text('Uložit do telefonu'),
                onPressed: () => ref.read(databazeProvider).ulozKontaktZNli(detail!.sNazvem(nazev)),
              ),
            TextButton.icon(
              icon: const Icon(Icons.person_add_alt),
              label: Text(ulozene.any((k) => k.role == RoleKontaktu.hospodar) ? 'Přidat kontakt' : 'Přidat hospodáře'),
              onPressed: () => upravKontakt(context, kod: kod, nazev: nazev),
            ),
          ],
        ),
      ],
    );
  }
}

/// Formulář kontaktu: nový pro honitbu [kod], nebo úprava existujícího.
Future<void> upravKontakt(BuildContext context, {KontaktHonitby? kontakt, String? kod, String? nazev}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _KontaktFormular(kontakt: kontakt, kod: kontakt?.honitbaKod ?? kod!, nazev: kontakt?.honitbaNazev ?? nazev!),
    );

class _KontaktFormular extends ConsumerStatefulWidget {
  const _KontaktFormular({this.kontakt, required this.kod, required this.nazev});

  final KontaktHonitby? kontakt;
  final String kod;
  final String nazev;

  @override
  ConsumerState<_KontaktFormular> createState() => _KontaktFormularState();
}

class _KontaktFormularState extends ConsumerState<_KontaktFormular> {
  late RoleKontaktu _role = widget.kontakt?.role ?? RoleKontaktu.hospodar;
  late final _jmeno = TextEditingController(text: widget.kontakt?.jmeno);
  late final _organizace = TextEditingController(text: widget.kontakt?.organizace);
  late final _telefon = TextEditingController(text: widget.kontakt?.telefon);
  late final _email = TextEditingController(text: widget.kontakt?.email);
  late final _poznamka = TextEditingController(text: widget.kontakt?.poznamka);
  String? _chybaTelefonu;

  @override
  void dispose() {
    for (final c in [_jmeno, _organizace, _telefon, _email, _poznamka]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _uloz() async {
    final telefon = textNeboNull(_telefon);
    final email = textNeboNull(_email);
    // Bez čísla by v terénu nešlo zavolat, proto se překlep hlásí hned.
    if (telefon == null ? email == null : telefonniCislo(telefon) == null) {
      setState(() => _chybaTelefonu = telefon == null ? 'Vyplňte telefon nebo e-mail' : 'Zadejte devět číslic');
      return;
    }
    await ref
        .read(databazeProvider)
        .ulozKontakt(
          KontaktyHonitebCompanion(
            honitbaKod: Value(widget.kod),
            honitbaNazev: Value(widget.nazev),
            role: Value(_role),
            jmeno: Value(textNeboNull(_jmeno)),
            organizace: Value(textNeboNull(_organizace)),
            telefon: Value(telefon),
            email: Value(email),
            poznamka: Value(textNeboNull(_poznamka)),
            zNli: const Value(false),
          ),
          id: widget.kontakt?.id,
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _smaz() async {
    final ano = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Smazat kontakt?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Ponechat')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Smazat')),
        ],
      ),
    );
    if (ano != true) return;
    await ref.read(databazeProvider).smazKontakt(widget.kontakt!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget pole(String popis, TextEditingController c, {TextInputType? typ, String? chyba}) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextField(
        controller: c,
        keyboardType: typ,
        textCapitalization: typ == null ? TextCapitalization.words : TextCapitalization.none,
        decoration: InputDecoration(labelText: popis, errorText: chyba),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Kontakt: ${widget.nazev}', style: text.titleLarge)),
                  if (widget.kontakt != null)
                    IconButton(tooltip: 'Smazat', icon: const Icon(Icons.delete_outline), onPressed: _smaz),
                ],
              ),
              const SizedBox(height: Mezery.stredni),
              DropdownButtonFormField<RoleKontaktu>(
                initialValue: _role,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Kdo to je'),
                items: [for (final r in RoleKontaktu.values) DropdownMenuItem(value: r, child: Text(r.nazev))],
                onChanged: (v) => setState(() => _role = v!),
              ),
              pole('Jméno', _jmeno),
              pole('Telefon', _telefon, typ: TextInputType.phone, chyba: _chybaTelefonu),
              pole('E-mail', _email, typ: TextInputType.emailAddress),
              pole('Spolek nebo firma', _organizace),
              pole('Poznámka', _poznamka, typ: TextInputType.text),
              const SizedBox(height: Mezery.velke),
              FilledButton.icon(onPressed: _uloz, icon: const Icon(Icons.check), label: const Text('Uložit')),
            ],
          ),
        ),
      ),
    );
  }
}
