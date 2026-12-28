import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// A throwaway row shape decoded from the mock server's `/api/customers`.
class MockCustomerRow {
  const MockCustomerRow({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    required this.status,
    required this.revenue,
  });

  factory MockCustomerRow.fromJson(Map<String, Object?> json) =>
      MockCustomerRow(
        id: json['id']! as String,
        name: json['name']! as String,
        email: json['email']! as String,
        city: json['city']! as String,
        status: json['status']! as String,
        revenue: (json['revenue']! as num).toDouble(),
      );

  final String id;
  final String name;
  final String email;
  final String city;
  final String status;
  final double revenue;
}

/// Loads customers from the local mock server (`example/mock/mock_server.dart`).
///
/// The page exists to prove the design-system widgets can render live HTTP
/// data without any networking dependency: `dart:io` is enough for a local
/// dev server. It degrades to an explained empty state when the server is not
/// running, so the gallery stays usable without extra setup.
class MockApiPage extends StatefulWidget {
  const MockApiPage({super.key, this.baseUrl = 'http://127.0.0.1:8080'});

  /// Base URL of the mock server.
  final String baseUrl;

  @override
  State<MockApiPage> createState() => _MockApiPageState();
}

class _MockApiPageState extends State<MockApiPage> {
  bool _loading = false;
  String? _error;
  List<MockCustomerRow> _rows = <MockCustomerRow>[];

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = HttpClient();
      final request = await client.getUrl(
        Uri.parse('${widget.baseUrl}/api/customers?pageSize=25'),
      );
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      client.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(body) as Map<String, Object?>;
      final items = (decoded['items']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(MockCustomerRow.fromJson)
          .toList();
      if (!mounted) return;
      setState(() {
        _rows = items;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LxPageHeader(
          title: 'Mock API',
          subtitle: 'Live data from example/mock/mock_server.dart',
          actions: <Widget>[
            LxButton(
              label: 'Load customers',
              icon: Icons.refresh_rounded,
              onPressed: _loading ? null : _load,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_error != null)
          LxAlertBanner(
            tone: LxAlertTone.warning,
            title: 'Mock server not reachable',
            message:
                'Start it with: dart run example/mock/mock_server.dart\n$_error',
          ),
        if (_loading)
          const LxSkeletonList(itemCount: 4)
        else if (_rows.isEmpty && _error == null)
          const LxEmptyState(
            title: 'No data yet',
            subtitle: 'Press "Load customers" to query the mock server.',
          )
        else
          LxEnterpriseTable<MockCustomerRow>(
            items: _rows,
            columns: <LxTableColumn<MockCustomerRow>>[
              LxTableColumn<MockCustomerRow>(
                key: 'id',
                label: 'ID',
                cellBuilder: (_, MockCustomerRow r) => Text(r.id),
              ),
              LxTableColumn<MockCustomerRow>(
                key: 'name',
                label: 'Name',
                cellBuilder: (_, MockCustomerRow r) => Text(r.name),
              ),
              LxTableColumn<MockCustomerRow>(
                key: 'city',
                label: 'City',
                cellBuilder: (_, MockCustomerRow r) => Text(r.city),
              ),
              LxTableColumn<MockCustomerRow>(
                key: 'status',
                label: 'Status',
                cellBuilder: (_, MockCustomerRow r) => LxStatusChip(
                  label: r.status,
                  tone: r.status == 'active'
                      ? LxStatusTone.success
                      : LxStatusTone.warning,
                ),
              ),
              LxTableColumn<MockCustomerRow>(
                key: 'revenue',
                label: 'Revenue',
                numeric: true,
                cellBuilder: (_, MockCustomerRow r) =>
                    Text('${r.revenue.toStringAsFixed(0)} EGP'),
              ),
            ],
          ),
        const SizedBox(height: 12),
        Text(
          'Requires the mock server on ${widget.baseUrl}.',
          style: tokens.caption,
        ),
      ],
    );
  }
}
