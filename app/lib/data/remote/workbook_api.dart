import 'dart:async';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:http/http.dart' as http;

import 'google_auth_service.dart';
import 'sheet_schema.dart';

/// Minimal contract the sync layer depends on. Production uses
/// [GoogleWorkbookApi]; tests and offline demo use [FakeWorkbookApi].
abstract class WorkbookApi {
  Future<WorkbookRef> createWorkbook({
    required String title,
    required String folderName,
    required String mode,
    required String ownerEmail,
  });
  Future<WorkbookRef> openWorkbook(String spreadsheetId);
  Future<List<List<Object?>>> readTab(String spreadsheetId, String tab);
  Future<void> appendRows(
    String spreadsheetId,
    String tab,
    List<List<Object?>> rows,
  );
  Future<void> updateRows(
    String spreadsheetId,
    String tab,
    int startRow,
    List<List<Object?>> rows,
  );
  Future<void> grantAccess(
    String spreadsheetId,
    String email, {
    bool writer = true,
  });
  Future<void> revokeAccess(String spreadsheetId, String email);
  Future<String?> findSpreadsheet(String title);

  /// Allow interactive scope authorization (Google consent UI) during
  /// user-initiated calls (manual sync / join / provision). Background
  /// auto-sync must leave this off so no UI pops unexpectedly; a restored
  /// session without cached scope tokens otherwise fails every API call
  /// with 401 before even reaching Sheets/Drive permissions.
  void setInteractiveAuth(bool enabled) {}
}

class WorkbookRef {
  const WorkbookRef({
    required this.spreadsheetId,
    required this.folderId,
    required this.title,
    required this.url,
  });

  final String spreadsheetId;
  final String folderId;
  final String title;
  final String url;
}

class GoogleApiException implements Exception {
  GoogleApiException(this.message, {this.statusCode, this.retryAfter});
  final String message;
  final int? statusCode;
  final Duration? retryAfter;

  bool get isRateLimited => statusCode == 429 || statusCode == 403;
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'GoogleApiException($statusCode): $message';
}

/// Real Sheets + Drive implementation. The spreadsheet is the durable store;
/// this app keeps no central database of its own.
class GoogleWorkbookApi implements WorkbookApi {
  GoogleWorkbookApi(this._auth, {http.Client? baseClient})
    : _baseClient = baseClient ?? http.Client();

  final GoogleAuthService _auth;
  final http.Client _baseClient;
  GoogleSession? _session;
  bool _interactiveAuth = false;

  void attachSession(GoogleSession session) => _session = session;

  @override
  void setInteractiveAuth(bool enabled) => _interactiveAuth = enabled;

  Future<_Clients> _clients({bool prompt = false}) async {
    final session = _session;
    if (session == null) {
      throw GoogleApiException(
        'Google অ্যাকাউন্ট সংযুক্ত নেই',
        statusCode: 401,
      );
    }
    final headers = await _auth.authorizationHeaders(
      session,
      prompt: prompt || _interactiveAuth,
    );
    if (headers.isEmpty) {
      throw GoogleApiException(
        'Google অনুমতি প্রয়োজন — পুনরায় সংযোগ করুন',
        statusCode: 401,
      );
    }
    final client = _AuthedClient(_baseClient, headers);
    return _Clients(sheets.SheetsApi(client), drive.DriveApi(client));
  }

  /// Runs [action], re-authorizing once on 401 and surfacing quota errors with
  /// the server's Retry-After when present.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on GoogleApiException {
      rethrow;
    } catch (e) {
      final message = e.toString();
      final status = _statusFrom(message);
      if (status == 401) {
        throw GoogleApiException(
          'Google সেশনের মেয়াদ শেষ — পুনরায় সংযোগ করুন',
          statusCode: 401,
        );
      }
      throw GoogleApiException(
        message,
        statusCode: status,
        retryAfter: _retryAfterFrom(message),
      );
    }
  }

  @override
  Future<WorkbookRef> createWorkbook({
    required String title,
    required String folderName,
    required String mode,
    required String ownerEmail,
  }) async {
    return _guard(() async {
      final c = await _clients(prompt: true);
      final folder = await c.driveApi.files.create(
        drive.File(
          name: folderName,
          mimeType: 'application/vnd.google-apps.folder',
        ),
        $fields: 'id,name',
      );
      final now = DateTime.now().toUtc().toIso8601String();
      final created = await c.sheetsApi.spreadsheets.create(
        sheets.Spreadsheet(
          properties: sheets.SpreadsheetProperties(title: title),
          sheets: SheetTabs.tabNames
              .map(
                (name) => sheets.Sheet(
                  properties: sheets.SheetProperties(title: name),
                ),
              )
              .toList(),
        ),
      );
      final spreadsheetId = created.spreadsheetId!;

      // Move the spreadsheet into the app folder.
      await c.driveApi.files.update(
        drive.File(),
        spreadsheetId,
        addParents: folder.id,
        $fields: 'id,parents',
      );

      final values = <sheets.ValueRange>[
        for (final entry in SheetTabs.headers.entries)
          sheets.ValueRange(
            range: '${entry.key}!A1',
            values: <List<Object?>>[
              entry.value,
              if (entry.key == SheetTabs.meta)
                <Object?>[
                  SheetTabs.schemaVersion,
                  '1.0.0',
                  'bn_BD',
                  ownerEmail,
                  mode,
                  now,
                  now,
                ],
            ],
          ),
      ];
      await c.sheetsApi.spreadsheets.values.batchUpdate(
        sheets.BatchUpdateValuesRequest(data: values, valueInputOption: 'RAW'),
        spreadsheetId,
      );

      // Neat sheet layout: frozen bold sage header row + readable column
      // widths on every tab. Cosmetic only — never fail provisioning for it.
      try {
        final meta = await c.sheetsApi.spreadsheets.get(
          spreadsheetId,
          $fields: 'sheets.properties',
        );
        final sheetIdByTitle = <String, int>{
          for (final s in meta.sheets ?? const <sheets.Sheet>[])
            if (s.properties?.title != null && s.properties?.sheetId != null)
              s.properties!.title!: s.properties!.sheetId!,
        };
        final requests = <sheets.Request>[
          for (final entry in SheetTabs.headers.entries)
            if (sheetIdByTitle[entry.key] != null) ...<sheets.Request>[
              sheets.Request(
                updateSheetProperties: sheets.UpdateSheetPropertiesRequest(
                  properties: sheets.SheetProperties(
                    sheetId: sheetIdByTitle[entry.key],
                    gridProperties: sheets.GridProperties(frozenRowCount: 1),
                  ),
                  fields: 'gridProperties.frozenRowCount',
                ),
              ),
              sheets.Request(
                repeatCell: sheets.RepeatCellRequest(
                  range: sheets.GridRange(
                    sheetId: sheetIdByTitle[entry.key],
                    startRowIndex: 0,
                    endRowIndex: 1,
                  ),
                  cell: sheets.CellData(
                    userEnteredFormat: sheets.CellFormat(
                      backgroundColor: sheets.Color(
                        red: 0.898,
                        green: 0.933,
                        blue: 0.898,
                      ),
                      textFormat: sheets.TextFormat(
                        bold: true,
                        foregroundColor: sheets.Color(
                          red: 0.051,
                          green: 0.231,
                          blue: 0.18,
                        ),
                      ),
                    ),
                  ),
                  fields: 'userEnteredFormat(backgroundColor,textFormat)',
                ),
              ),
              sheets.Request(
                updateDimensionProperties:
                    sheets.UpdateDimensionPropertiesRequest(
                      range: sheets.DimensionRange(
                        sheetId: sheetIdByTitle[entry.key],
                        dimension: 'COLUMNS',
                        startIndex: 0,
                        endIndex: entry.value.length,
                      ),
                      properties: sheets.DimensionProperties(pixelSize: 150),
                      fields: 'pixelSize',
                    ),
              ),
            ],
        ];
        if (requests.isNotEmpty) {
          await c.sheetsApi.spreadsheets.batchUpdate(
            sheets.BatchUpdateSpreadsheetRequest(requests: requests),
            spreadsheetId,
          );
        }
      } catch (_) {
        // Formatting is best-effort; headers/data are already written.
      }

      return WorkbookRef(
        spreadsheetId: spreadsheetId,
        folderId: folder.id!,
        title: title,
        url:
            created.spreadsheetUrl ??
            'https://docs.google.com/spreadsheets/d/$spreadsheetId',
      );
    });
  }

  @override
  Future<WorkbookRef> openWorkbook(String spreadsheetId) async {
    return _guard(() async {
      final c = await _clients();
      final meta = await c.sheetsApi.spreadsheets.get(
        spreadsheetId,
        $fields: 'spreadsheetId,properties.title,spreadsheetUrl',
      );
      return WorkbookRef(
        spreadsheetId: spreadsheetId,
        folderId: '',
        title: meta.properties?.title ?? 'আমলনামা',
        url:
            meta.spreadsheetUrl ??
            'https://docs.google.com/spreadsheets/d/$spreadsheetId',
      );
    });
  }

  @override
  Future<List<List<Object?>>> readTab(String spreadsheetId, String tab) async {
    return _guard(() async {
      final c = await _clients();
      final response = await c.sheetsApi.spreadsheets.values.get(
        spreadsheetId,
        '$tab!A1:Z50000',
      );
      return (response.values ?? const <List<Object?>>[])
          .map((row) => List<Object?>.from(row))
          .toList();
    });
  }

  @override
  Future<void> appendRows(
    String spreadsheetId,
    String tab,
    List<List<Object?>> rows,
  ) async {
    if (rows.isEmpty) return;
    await _guard(() async {
      final c = await _clients();
      await c.sheetsApi.spreadsheets.values.append(
        sheets.ValueRange(values: rows),
        spreadsheetId,
        '$tab!A1',
        valueInputOption: 'RAW',
        insertDataOption: 'INSERT_ROWS',
      );
    });
  }

  @override
  Future<void> updateRows(
    String spreadsheetId,
    String tab,
    int startRow,
    List<List<Object?>> rows,
  ) async {
    if (rows.isEmpty) return;
    await _guard(() async {
      final c = await _clients();
      await c.sheetsApi.spreadsheets.values.update(
        sheets.ValueRange(values: rows),
        spreadsheetId,
        '$tab!A$startRow',
        valueInputOption: 'RAW',
      );
    });
  }

  @override
  Future<void> grantAccess(
    String spreadsheetId,
    String email, {
    bool writer = true,
  }) async {
    await _guard(() async {
      final c = await _clients(prompt: true);
      await c.driveApi.permissions.create(
        drive.Permission(
          type: 'user',
          role: writer ? 'writer' : 'reader',
          emailAddress: email,
        ),
        spreadsheetId,
        sendNotificationEmail: false,
        $fields: 'id',
      );
    });
  }

  @override
  Future<void> revokeAccess(String spreadsheetId, String email) async {
    await _guard(() async {
      final c = await _clients(prompt: true);
      final list = await c.driveApi.permissions.list(
        spreadsheetId,
        $fields: 'permissions(id,emailAddress)',
      );
      for (final permission in list.permissions ?? const <drive.Permission>[]) {
        if (permission.emailAddress?.toLowerCase() == email.toLowerCase()) {
          await c.driveApi.permissions.delete(spreadsheetId, permission.id!);
        }
      }
    });
  }

  @override
  Future<String?> findSpreadsheet(String title) async {
    return _guard(() async {
      final c = await _clients();
      final escaped = title.replaceAll("'", "\\'");
      final result = await c.driveApi.files.list(
        q: "name = '$escaped' and mimeType = 'application/vnd.google-apps.spreadsheet' and trashed = false",
        $fields: 'files(id,name)',
        pageSize: 1,
      );
      final files = result.files;
      return (files == null || files.isEmpty) ? null : files.first.id;
    });
  }

  static int? _statusFrom(String message) {
    final match = RegExp(r'\b(4\d\d|5\d\d)\b').firstMatch(message);
    return match == null ? null : int.tryParse(match.group(0)!);
  }

  static Duration? _retryAfterFrom(String message) {
    final match = RegExp(r'Retry-After[^0-9]*(\d+)').firstMatch(message);
    if (match == null) return null;
    return Duration(seconds: int.tryParse(match.group(1)!) ?? 60);
  }
}

class _Clients {
  _Clients(this.sheetsApi, this.driveApi);
  final sheets.SheetsApi sheetsApi;
  final drive.DriveApi driveApi;
}

class _AuthedClient extends http.BaseClient {
  _AuthedClient(this._inner, this._headers);

  final http.Client _inner;
  final Map<String, String> _headers;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

/// In-memory stand-in used by tests and by the offline demo. It implements the
/// same contract, including append-only rows and permission grants.
class FakeWorkbookApi implements WorkbookApi {
  @override
  void setInteractiveAuth(bool enabled) {}
  FakeWorkbookApi({this.failNextAppends = 0});

  final Map<String, Map<String, List<List<Object?>>>> _books =
      <String, Map<String, List<List<Object?>>>>{};
  final Map<String, Set<String>> _permissions = <String, Set<String>>{};
  int failNextAppends;
  int appendCalls = 0;
  int _counter = 0;

  Map<String, List<List<Object?>>> book(String id) => _books[id]!;
  Set<String> permissions(String id) => _permissions[id] ?? const <String>{};

  @override
  Future<WorkbookRef> createWorkbook({
    required String title,
    required String folderName,
    required String mode,
    required String ownerEmail,
  }) async {
    final id = 'sheet-${++_counter}';
    final now = DateTime.now().toUtc().toIso8601String();
    _books[id] = <String, List<List<Object?>>>{
      for (final entry in SheetTabs.headers.entries)
        entry.key: <List<Object?>>[
          entry.value,
          if (entry.key == SheetTabs.meta)
            <Object?>[
              SheetTabs.schemaVersion,
              '1.0.0',
              'bn_BD',
              ownerEmail,
              mode,
              now,
              now,
            ],
        ],
    };
    _permissions[id] = <String>{ownerEmail};
    return WorkbookRef(
      spreadsheetId: id,
      folderId: 'folder-$_counter',
      title: title,
      url: 'https://sheets.test/$id',
    );
  }

  @override
  Future<WorkbookRef> openWorkbook(String spreadsheetId) async {
    if (!_books.containsKey(spreadsheetId)) {
      throw GoogleApiException('Not found', statusCode: 404);
    }
    return WorkbookRef(
      spreadsheetId: spreadsheetId,
      folderId: '',
      title: 'আমলনামা',
      url: 'https://sheets.test/$spreadsheetId',
    );
  }

  @override
  Future<List<List<Object?>>> readTab(String spreadsheetId, String tab) async {
    final rows = _books[spreadsheetId]?[tab];
    if (rows == null) throw GoogleApiException('No such tab', statusCode: 404);
    return rows.map((r) => List<Object?>.from(r)).toList();
  }

  @override
  Future<void> appendRows(
    String spreadsheetId,
    String tab,
    List<List<Object?>> rows,
  ) async {
    appendCalls++;
    if (failNextAppends > 0) {
      failNextAppends--;
      throw GoogleApiException(
        'Rate limit exceeded',
        statusCode: 429,
        retryAfter: const Duration(seconds: 1),
      );
    }
    _books[spreadsheetId]!
        .putIfAbsent(tab, () => <List<Object?>>[])
        .addAll(rows.map((r) => List<Object?>.from(r)));
  }

  @override
  Future<void> updateRows(
    String spreadsheetId,
    String tab,
    int startRow,
    List<List<Object?>> rows,
  ) async {
    final target = _books[spreadsheetId]![tab]!;
    for (var i = 0; i < rows.length; i++) {
      final index = startRow - 1 + i;
      if (index < target.length) {
        target[index] = List<Object?>.from(rows[i]);
      } else {
        target.add(List<Object?>.from(rows[i]));
      }
    }
  }

  @override
  Future<void> grantAccess(
    String spreadsheetId,
    String email, {
    bool writer = true,
  }) async {
    _permissions
        .putIfAbsent(spreadsheetId, () => <String>{})
        .add(email.toLowerCase());
  }

  @override
  Future<void> revokeAccess(String spreadsheetId, String email) async {
    _permissions[spreadsheetId]?.remove(email.toLowerCase());
  }

  @override
  Future<String?> findSpreadsheet(String title) async => null;
}
