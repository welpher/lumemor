import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/i18n.dart';
import 'package:lumemor/core/i18n_catalog.g.dart';

/// Keys this slice's UI reads. Every one must already exist in the shared
/// files: the slice adds no copy of its own.
const usedKeys = [
  'app_name',
  'nav_timeline',
  'nav_albums',
  'nav_people',
  'nav_me',
  'nav_memories',
  'nav_search',
  'nav_trash',
  'nav_coming_later',
  'mobile_backup_entry',
  'mobile_backup_done',
  'mobile_backup_running',
  'mobile_backup_waiting_wifi',
  'mobile_backup_failed',
  'mobile_select_count',
  'mobile_select_all',
  'mobile_select_cancel',
  'mobile_favorite_done',
  'mobile_trash_done',
  'mobile_unnamed_entry',
  'mobile_unnamed_title',
  'mobile_unnamed_group',
  'mobile_unnamed_hint',
  'mobile_unnamed_years',
  'mobile_unnamed_note',
  'mobile_name_title',
  'mobile_name_field',
  'mobile_name_placeholder',
  'mobile_name_hint',
  'mobile_name_merge',
  'mobile_name_meta',
  'mobile_name_note',
  'mobile_name_save',
  'mobile_name_saving',
  'mobile_name_done',
  'mobile_name_merged',
  'mobile_name_gone',
  // The memory player (§7.16): the pin's five keys.
  'mobile_memory_all',
  'mobile_memory_play',
  'mobile_memory_pause',
  'mobile_memory_empty',
  'mobile_memory_hint',
  // The player's states reuse the shared faces: the §7.33 card and the
  // album-detail loading line (a memory IS an album read).
  'unreachable_title',
  'unreachable_body',
  'unreachable_action',
  'unreachable_footnote',
  'albums_detail_loading',
  'people_loading',
  'people_empty_title',
  'people_empty',
  'people_photo_count',
  'people_face_count',
  'people_unnamed_loading',
  'people_unnamed_empty_title',
  'people_unnamed_empty',
  'people_unnamed_count',
  'people_back',
  'action_more',
  'asset_favorite_label',
  'asset_archive',
  'asset_live_photo_label',
  'archive_done',
  'memories_photo_count',
  'albums_photo_count',
  'timeline_loading',
  'timeline_empty_title',
  'timeline_empty_body',
  'internal',
  'action_retry',
  'search_back',
  // The 2026-12-01 pin three: the backup switches, the me groups and the
  // generic back.
  'action_back',
  'mobile_backup_auto',
  'mobile_backup_auto_note',
  'mobile_backup_wifi_only',
  'mobile_backup_wifi_only_note',
  'mobile_backup_charging_only',
  'mobile_backup_charging_only_note',
  'mobile_backup_delete_originals',
  'mobile_backup_delete_originals_note',
  'mobile_backup_background_note',
  'mobile_me_browse',
  'mobile_me_settings',
  'mobile_me_about',
  'mobile_me_instance',
  'mobile_me_version',
  'mobile_me_pair_device',
  'mobile_me_sign_out',
  // The browse walls (§7.20): the four new keys this slice adds, plus every
  // desktop key the three pages reuse for their actions and states.
  'mobile_favorites_sub',
  'mobile_archived_sub',
  'mobile_trash_sub',
  'mobile_unfavorite_done',
  'favorites_empty_title',
  'favorites_empty_body',
  'favorites_loading',
  'archive_empty_title',
  'archive_empty_body',
  'archive_loading',
  'trash_empty_title',
  'trash_empty_body',
  'trash_loading',
  'trash_delete_confirm',
  'trash_batch_delete_title',
  'trash_batch_delete_body',
  'trash_batch_delete_done',
  'trash_batch_restore_done',
  'unarchive_done',
  'asset_unarchive',
  'action_restore',
  // The me groups reuse the desktop keys (§7.13).
  'nav_places',
  'nav_favorites',
  'nav_archived',
  'settings_appearance_title',
  'settings_appearance_locale',
  'settings_devices_title',
  // The browse-depth slice: the viewer (§7.9), the search surface (§7.10) and
  // places (§7.11). Every one is an existing catalog key -- the slice invents
  // no copy of its own (README: the key gaps it reported instead).
  'viewer_info_title',
  'viewer_info_section',
  'viewer_info_loading',
  'viewer_info_failed',
  'viewer_faces_placeholder',
  'viewer_processing',
  'viewer_live_play',
  'viewer_live_stop',
  'asset_favorite_label',
  'action_unfavorite',
  'asset_video_label',
  'memories_play_action',
  'memories_pause_action',
  'person_not_found',
  'search_query_placeholder',
  'search_loading',
  'search_match_count',
  'search_match_count_so_far',
  'search_browse_count',
  'search_browse_hint',
  'search_empty_title',
  'search_empty_body',
  'places_loading',
  'places_empty_title',
  'places_empty_body',
  'places_map_summary',
  'places_bar_count',
  'places_card_span',
  'places_photo_count',
  'places_year_range',
  'place_loading',
  'place_empty_title',
  'place_empty_body',
  'mobile_places_list',
  'mobile_places_map',
  // The 2026-12-02 pin: the search filter chips (video reuses
  // `asset_video_label`), the empty query's two groups and the heat map's
  // tile degradation line.
  'mobile_search_filter_all',
  'mobile_search_filter_photos',
  'mobile_search_recent',
  'mobile_search_by_meaning',
  'mobile_map_tiles_unavailable',
  // The pairing slice (§7.12): the first-run flow, the login face and the
  // two sentences the flow reuses from the desktop's sign-in family. Every
  // one is an existing catalog key -- the slice adds no copy of its own
  // (README: the key gaps it reported instead).
  'mobile_pair_scanning',
  'mobile_pair_scanning_hint',
  'mobile_pair_found',
  'mobile_pair_found_hint',
  'mobile_pair_connect',
  'mobile_pair_rescan',
  'mobile_pair_qr',
  'mobile_pair_manual',
  // The ten sentences §7.13's 2026-12-02 pin two ratified: the empty state,
  // the one-time HTTP notice, the TOFU alert, the version hint, the manual
  // hint, the camera failure, the connecting label, the tagline, the found
  // badge, and the sign-out sheet's body.
  'mobile_pair_empty',
  'mobile_pair_http_notice',
  'mobile_pair_tofu_changed',
  'mobile_pair_version_newer',
  'mobile_pair_manual_hint',
  'mobile_pair_camera_unavailable',
  'mobile_pair_connecting',
  'mobile_pair_tagline',
  'mobile_pair_found_badge',
  'mobile_sign_out_body',
  // The pair-a-new-device sheet (§7.13's 2026-12-03 pin): the nine new keys.
  'mobile_pair_invite_body',
  'mobile_pair_invite_warning',
  'mobile_pair_invite_expiry',
  'mobile_pair_invite_expired',
  'mobile_pair_invite_refresh',
  'mobile_pair_invite_loading',
  'mobile_pair_invite_error',
  'mobile_pair_invite_limited',
  'mobile_pair_invite_qr_label',
  'login_title',
  'login_description',
  'login_email',
  'login_password',
  'login_submit',
  'login_expired_notice',
  'login_retry_in',
  'auth_invalid_credentials',
  'auth_rate_limited',
  'pairing_token_invalid',
  'common_cancel',
  'action_sign_out',
];

void main() {
  test('the generated catalog matches the shared JSON files', () {
    for (final locale in kLumemorLocales) {
      final file = File('../i18n/$locale.json');
      expect(file.existsSync(), isTrue, reason: file.path);
      final source = (jsonDecode(file.readAsStringSync()) as Map)
          .cast<String, String>();
      final generated = kLumemorCatalogs[locale]!;
      expect(generated.keys.toSet(), source.keys.toSet(), reason: locale);
      for (final entry in source.entries) {
        expect(
          generated[entry.key],
          entry.value,
          reason: '$locale/${entry.key}',
        );
      }
    }
  });

  test('every key this slice reads exists in both catalogs', () {
    for (final key in usedKeys) {
      for (final locale in kLumemorLocales) {
        expect(
          kLumemorCatalogs[locale]!.containsKey(key),
          isTrue,
          reason: '$key missing from $locale',
        );
      }
    }
  });

  test('plural forms follow the locale', () {
    final en = LumemorI18n('en');
    final zh = LumemorI18n('zh-Hans');
    expect(en.t('archive_done', {'count': 1}), 'Archived 1 photo.');
    expect(en.t('archive_done', {'count': 3}), 'Archived 3 photos.');
    final zhArchived = zh.t('archive_done', {'count': 3});
    expect(zhArchived, contains('3'));
    expect(zhArchived, isNot(contains('photos')));
    expect(en.t('mobile_select_count', {'n': 2}), '2 selected');
    expect(en.t('mobile_backup_failed', {'n': 3}), "3 photos didn't upload");
    expect(en.t('mobile_favorite_done', {'count': 1}), 'Favorited 1 photo.');
    expect(en.t('mobile_favorite_done', {'count': 3}), 'Favorited 3 photos.');
    expect(
      en.t('mobile_favorites_sub', {'n': 1}),
      '1 photo · the ones you starred, newest first',
    );
    expect(
      en.t('mobile_trash_sub', {'n': 9, 'days': 30}),
      '9 photos · cleared automatically in 30 days',
    );
    expect(zh.t('mobile_favorites_sub', {'n': 3}), '3 张 · 你标记的，按时间排');
    expect(zh.t('mobile_trash_sub', {'n': 9, 'days': 30}), '9 张 · 30 天后自动清除');
    expect(
      en.t('mobile_trash_done', {'count': 2}),
      'Moved 2 photos to the trash.',
    );
    final zhSelected = zh.t('mobile_select_count', {'n': 2});
    expect(zhSelected, contains('2'));
    expect(zhSelected, isNot(contains('selected')));
  });

  test('the naming copy resolves in both locales', () {
    final en = LumemorI18n('en');
    final zh = LumemorI18n('zh-Hans');
    expect(
      en.t('mobile_name_merge', {'name': 'Ada'}),
      '\u201cAda\u201d already exists \u2014 saving will merge.',
    );
    expect(
      en.t('mobile_name_meta', {'n': 6, 'years': '2023\u20132025'}),
      '6 photos \u00b7 most often in 2023\u20132025',
    );
    expect(en.t('mobile_name_done', {'name': 'Ada'}), 'Named \u201cAda\u201d');
    expect(zh.t('mobile_name_merge', {'name': '妈妈'}), '已有「妈妈」，保存会合并。');
    expect(zh.t('mobile_name_title'), '为这组命名');
    expect(zh.t('mobile_unnamed_entry', {'n': 4}), '还有 4 位待命名');
    expect(
      zh.t('mobile_name_meta', {'n': 6, 'years': '2023\u20132025'}),
      '6 张照片 · 最常见于 2023\u20132025',
    );
  });

  test('the memory player copy is the pin verbatim in zh', () {
    final en = LumemorI18n('en');
    final zh = LumemorI18n('zh-Hans');
    // §7.16 names these five, in this wording.
    expect(zh.t('mobile_memory_all'), '全部照片');
    expect(zh.t('mobile_memory_play'), '播放');
    expect(zh.t('mobile_memory_pause'), '暂停');
    expect(zh.t('mobile_memory_empty'), '这本回忆还没有照片');
    expect(zh.t('mobile_memory_hint'), '轻点暂停 · 左右切换');
    // The English counterparts, in the catalog's voice.
    expect(en.t('mobile_memory_all'), 'All photos');
    expect(en.t('mobile_memory_play'), 'Play');
    expect(en.t('mobile_memory_pause'), 'Pause');
    expect(en.t('mobile_memory_empty'), 'This memory has no photos yet');
    expect(
      en.t('mobile_memory_hint'),
      'Tap to pause · tap the sides to switch',
    );
    // The cannot-open face is §7.33's card, not a new one.
    expect(en.t('unreachable_action'), 'Back to the timeline');
    expect(zh.t('unreachable_action'), '回到时间线');
  });

  test('simple placeholders, counts and sentences resolve', () {
    final en = LumemorI18n('en');
    expect(en.t('memories_photo_count', {'count': 18}), '18 photos');
    expect(en.t('viewer_trashed_done'), 'Moved to the trash.');
    expect(en.t('internal'), 'Something went wrong. Please try again.');
  });

  test('the pin-three copy resolves in both locales', () {
    final en = LumemorI18n('en');
    final zh = LumemorI18n('zh-Hans');
    // The zh-Hans values are the pin's own; the English is their counterpart.
    expect(zh.t('mobile_backup_auto'), '自动备份');
    expect(zh.t('mobile_backup_auto_note'), '关掉 App 也会继续。');
    expect(zh.t('mobile_backup_delete_originals'), '上传后删原件');
    expect(zh.t('mobile_backup_delete_originals_note'), '服务器核对校验和之后才删。');
    expect(
      zh.t('mobile_backup_background_note'),
      '备份在后台跑，关掉 App 也会继续；iOS 不保证立刻，打开就补。',
    );
    expect(zh.t('mobile_me_browse'), '浏览');
    expect(zh.t('mobile_me_pair_device'), '配对新设备');
    expect(zh.t('mobile_me_sign_out'), '退出登录');
    expect(zh.t('action_back'), '返回');
    expect(en.t('mobile_backup_wifi_only_note'), 'Mobile data is expensive.');
    expect(en.t('mobile_me_instance'), 'Instance');
    expect(en.t('action_back'), 'Back');
  });

  test('the browse-depth gap copy resolves in both locales', () {
    final en = LumemorI18n('en');
    final zh = LumemorI18n('zh-Hans');
    // The zh-Hans values are §7.13's 2026-12-02 pin, verbatim.
    expect(zh.t('mobile_search_filter_all'), '全部');
    expect(zh.t('mobile_search_filter_photos'), '照片');
    expect(zh.t('mobile_search_recent'), '最近');
    expect(zh.t('mobile_search_by_meaning'), '试试按意思搜');
    expect(zh.t('mobile_map_tiles_unavailable'), '瓦片不可用——检查网络或配置；热力仍在');
    expect(en.t('mobile_search_filter_all'), 'All');
    // The video chip is the desktop key, not a new one.
    expect(en.t('asset_video_label'), 'Video');
    // The mobile line must never promise pins: the map is not clickable.
    expect(en.t('mobile_map_tiles_unavailable'), isNot(contains('pins')));
  });

  test('the pairing copy matches the pin in both locales', () {
    final en = LumemorI18n('en');
    final zh = LumemorI18n('zh-Hans');
    expect(en.t('mobile_pair_scanning'), 'Looking for your lumemor\u2026');
    expect(en.t('mobile_pair_connect'), 'Connect');
    expect(
      zh.t('mobile_pair_scanning'),
      '\u6b63\u5728\u627e\u4f60\u7684 lumemor\u2026',
    );
    expect(zh.t('mobile_pair_found'), '\u627e\u5230\u4e86');
    expect(zh.t('mobile_pair_connect'), '\u8fde\u63a5');
    expect(zh.t('login_submit'), '\u767b\u5f55');
    // The login face is the desktop's family, not a second set of words.
    expect(en.t('login_title'), 'Sign in');
    expect(
      zh.t('login_expired_notice'),
      '\u767b\u5f55\u5df2\u8fc7\u671f\uff0c\u8bf7\u91cd\u65b0\u767b\u5f55\u3002',
    );
    expect(
      en.t('login_retry_in', {'seconds': 900}),
      'You can try again in 900 seconds.',
    );
  });

  test('the pair-invite copy is the pin verbatim in both locales', () {
    final en = LumemorI18n('en');
    final zh = LumemorI18n('zh-Hans');
    // zh-Hans is §7.13's 2026-12-03 pin, word for word.
    expect(
      zh.t('mobile_pair_invite_body'),
      '在你的另一台设备上打开 lumemor，扫这个码就会登录你的账户。',
    );
    expect(
      zh.t('mobile_pair_invite_warning'),
      '这张码等于你的登录：5 分钟内有效，只能扫一次；别发给别人。',
    );
    expect(zh.t('mobile_pair_invite_expiry', {'time': '4:32'}), '4:32 后失效');
    expect(zh.t('mobile_pair_invite_expired'), '二维码已失效');
    expect(zh.t('mobile_pair_invite_refresh'), '刷新二维码');
    expect(zh.t('mobile_pair_invite_loading'), '正在生成二维码…');
    expect(zh.t('mobile_pair_invite_error'), '没能生成二维码，检查网络后重试。');
    expect(zh.t('mobile_pair_invite_limited'), '生成次数用完了，稍后再试。');
    expect(zh.t('mobile_pair_invite_qr_label'), '配对新设备的二维码');
    // The one changed value: the first-run scan is the SAME account's other
    // device, not a family member's code.
    expect(zh.t('mobile_pair_qr'), '扫另一台设备的码');

    // The English counterparts.
    expect(
      en.t('mobile_pair_invite_body'),
      'Open lumemor on your other device and scan this code to sign in as '
      'you.',
    );
    expect(
      en.t('mobile_pair_invite_warning'),
      "This code is your sign-in: valid for five minutes, single use. Don't "
      'share it.',
    );
    expect(
      en.t('mobile_pair_invite_expiry', {'time': '4:32'}),
      'Expires in 4:32',
    );
    expect(en.t('mobile_pair_invite_expired'), 'This code has expired');
    expect(en.t('mobile_pair_invite_refresh'), 'Refresh code');
    expect(en.t('mobile_pair_invite_loading'), 'Creating the code…');
    expect(
      en.t('mobile_pair_invite_error'),
      "Couldn't create the code. Check the network and try again.",
    );
    expect(
      en.t('mobile_pair_invite_limited'),
      "You've generated too many codes. Try again later.",
    );
    expect(
      en.t('mobile_pair_invite_qr_label'),
      'Pairing code for a new device',
    );
    expect(en.t('mobile_pair_qr'), 'Scan a code from your other device');
    // The warning's two facts are the pin's: a five-minute window and single
    // use. The countdown sentence itself carries no number, so a server that
    // answers a shorter one never contradicts the copy.
    expect(en.t('mobile_pair_invite_warning'), contains('five minutes'));
    expect(en.t('mobile_pair_invite_warning'), contains('single use'));
    expect(en.t('mobile_pair_invite_error'), isNot(contains('{time}')));
  });

  test('the pairing follow-up copy is the pin verbatim in zh', () {
    final en = LumemorI18n('en');
    final zh = LumemorI18n('zh-Hans');
    // zh-Hans is §7.13's 2026-12-02 pin two, §④, word for word (the manual
    // hint's address is prose on screen, so its markdown backticks are not
    // stored).
    expect(zh.t('mobile_pair_empty'), '没有找到实例——确认手机和它在一个 Wi-Fi 下。');
    expect(zh.t('mobile_pair_http_notice'), '第一次连接用的是 HTTP，同网段可见；之后建议换 HTTPS。');
    expect(zh.t('mobile_pair_tofu_changed'), '这台实例的证书变了。这不正常，先停下。');
    expect(zh.t('mobile_pair_version_newer'), '实例版本比 App 新，升级 App。');
    expect(zh.t('mobile_pair_manual_hint'), '地址形如 192.168.1.10:8244，只填地址与端口。');
    expect(zh.t('mobile_pair_camera_unavailable'), '相机用不了——改用下面的手动地址或扫码。');
    expect(zh.t('mobile_pair_connecting'), '正在连接…');
    expect(zh.t('mobile_pair_tagline'), '一个家，一个照片库。');
    expect(zh.t('mobile_pair_found_badge'), '找到了');
    expect(zh.t('mobile_sign_out_body'), '退出后要重新配对这台实例。');
    // The English counterparts match the catalog's voice.
    expect(en.t('mobile_pair_empty'), contains('same Wi-Fi'));
    expect(en.t('mobile_pair_connecting'), 'Connecting…');
    expect(en.t('mobile_pair_tagline'), 'One home, one photo library.');
    expect(en.t('mobile_pair_found_badge'), 'Found');
    expect(en.t('mobile_sign_out_body'), contains('pair this instance again'));
  });

  test('missing keys are reported by has()', () {
    final en = LumemorI18n('en');
    // The assert fires in tests; reading the return value is only possible
    // with asserts disabled, so just prove the lookup reports absence.
    expect(en.has('not_a_key'), isFalse);
  });

  test('the locale resolver keeps en and zh-Hans, falls back to en', () {
    expect(LumemorI18n.resolve(const Locale('en')), 'en');
    expect(LumemorI18n.resolve(const Locale('zh')), 'zh-Hans');
    expect(
      LumemorI18n.resolve(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      'en',
    );
    expect(LumemorI18n.resolve(const Locale('ja')), 'en');
  });
}
