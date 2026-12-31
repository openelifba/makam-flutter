import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_language.dart';
import '../providers/prayer_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/makam_theme.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onLocationSaved;

  const SettingsScreen({super.key, required this.onLocationSaved});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsProvider>();
      if (settings.countries.isEmpty) {
        settings.loadCountries(
          lat: settings.savedLat,
          lon: settings.savedLon,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(lang.str(LK.tabSettings))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle(lang.str(LK.settingsLanguage)),
          Card(
            color: MakamColors.surface,
            child: ListTile(
              title: Text(lang.str(LK.settingsLanguagePicker)),
              trailing: Text(
                '${lang.current.flag} ${lang.current.displayName}',
                style: const TextStyle(color: MakamColors.gold),
              ),
              onTap: () => _pickLanguage(context, lang),
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(lang.str(LK.settingsLocation)),
          Card(
            color: MakamColors.surface,
            child: Column(
              children: [
                ListTile(
                  title: Text(lang.str(LK.settingsSelectCountry)),
                  subtitle: Text(
                    settings.selectedCountry?.name ?? settings.savedCountryName,
                    style: const TextStyle(color: MakamColors.gold),
                  ),
                  trailing: settings.isLoadingCountries
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: MakamColors.gold),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: settings.isLoadingCountries
                      ? null
                      : () {
                          if (settings.countries.isEmpty) {
                            settings.loadCountries(
                              lat: settings.savedLat,
                              lon: settings.savedLon,
                            );
                            return;
                          }
                          _pickItem<String>(
                            context: context,
                            title: lang.str(LK.settingsSearchCountry),
                            items: settings.countries
                                .map((c) => (c.id, c.name))
                                .toList(),
                            onSelected: (id) {
                              final c = settings.countries
                                  .firstWhere((e) => e.id == id);
                              settings.selectCountry(
                                c,
                                lat: settings.savedLat,
                                lon: settings.savedLon,
                              );
                            },
                          );
                        },
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(lang.str(LK.settingsSelectCity)),
                  subtitle: Text(
                    settings.selectedCity?.name ?? settings.savedCityName,
                    style: const TextStyle(color: MakamColors.gold),
                  ),
                  trailing: settings.isLoadingCities
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: MakamColors.gold),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: settings.cities.isEmpty
                      ? null
                      : () => _pickItem<String>(
                            context: context,
                            title: lang.str(LK.settingsSearchCity),
                            items: settings.cities
                                .map((c) => (c.id, c.name))
                                .toList(),
                            onSelected: (id) {
                              final c = settings.cities
                                  .firstWhere((e) => e.id == id);
                              settings.selectCity(
                                c,
                                lat: settings.savedLat,
                                lon: settings.savedLon,
                              );
                            },
                          ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(lang.str(LK.settingsSelectDistrict)),
                  subtitle: Text(
                    settings.selectedDistrict?.name ??
                        settings.savedDistrictName,
                    style: const TextStyle(color: MakamColors.gold),
                  ),
                  trailing: settings.isLoadingDistricts
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: MakamColors.gold),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: settings.districts.isEmpty
                      ? null
                      : () => _pickItem<String>(
                            context: context,
                            title: lang.str(LK.settingsSearchDistrict),
                            items: settings.districts
                                .map((d) => (d.id, d.name))
                                .toList(),
                            onSelected: (id) {
                              final d = settings.districts
                                  .firstWhere((e) => e.id == id);
                              settings.selectDistrict(d);
                            },
                          ),
                ),
              ],
            ),
          ),
          if (settings.selectedDistrict != null) ...[
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: MakamColors.gold,
                foregroundColor: MakamColors.bg,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                final prayerVm = context.read<PrayerProvider>();
                await settings.saveSelectedLocation();
                await prayerVm.fetchPrayers(
                  districtId: settings.savedDistrictId,
                  locationLabel: settings.savedLocationLabel,
                  lat: settings.savedLat,
                  lon: settings.savedLon,
                );
                widget.onLocationSaved();
              },
              child: Text(lang.str(LK.settingsSave)),
            ),
          ],
          const SizedBox(height: 20),
          _sectionTitle(lang.str(LK.settingsNotifications)),
          Card(
            color: MakamColors.surface,
            child: SwitchListTile(
              activeThumbColor: MakamColors.gold,
              title: Text(lang.str(LK.settingsAzanReminder)),
              subtitle: Text(
                lang.str(LK.settingsAzanReminderDetail),
                style: const TextStyle(color: MakamColors.sandDim),
              ),
              value: settings.azanReminderEnabled,
              onChanged: settings.setAzanReminder,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: MakamColors.sandDim,
        ),
      ),
    );
  }

  void _pickLanguage(BuildContext context, LanguageProvider lang) {
    showModalBottomSheet(
      context: context,
      backgroundColor: MakamColors.bg,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: AppLanguage.values.map((l) {
          return ListTile(
            leading: Text(l.flag, style: const TextStyle(fontSize: 22)),
            title: Text(l.displayName),
            trailing: l == lang.current
                ? const Icon(Icons.check, color: MakamColors.gold)
                : null,
            onTap: () {
              lang.setLanguage(l);
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }

  void _pickItem<T>({
    required BuildContext context,
    required String title,
    required List<(T, String)> items,
    required void Function(T id) onSelected,
  }) {
    var query = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: MakamColors.bg,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final filtered = items
              .where((item) =>
                  query.isEmpty ||
                  item.$2.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.75,
            builder: (_, scrollCtrl) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: title,
                    ),
                    onChanged: (v) => setModalState(() => query = v),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final (id, label) = filtered[i];
                      return ListTile(
                        title: Text(label),
                        onTap: () {
                          Navigator.pop(ctx);
                          onSelected(id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
