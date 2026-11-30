import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  test(
    'Experience GET is public and POST sends only writable fields',
    () async {
      final record = {
        'id': 'example-id',
        'title': 'Mentor',
        'category_display': 'Volunteer',
        'star_count': 3,
      };
      final api = ApiClient(
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/experiences/');
          if (request.method == 'GET') {
            expect(request.headers['Authorization'], isNull);
            return http.Response(jsonEncode([record]), 200);
          }
          expect(request.method, 'POST');
          expect(request.headers['Authorization'], 'Token example');
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(
            body.keys,
            unorderedEquals([
              'company',
              'company_logo',
              'company_order',
              'title',
              'description',
              'category',
              'period',
              'ended_at',
              'is_featured',
              'order',
            ]),
          );
          expect(body['title'], 'Mentor');
          return http.Response(jsonEncode(record), 201);
        }),
      );
      final entry = (await api.getExperiences()).single;
      expect(entry.starCount, 3);
      expect(entry.company, isEmpty);
      expect(
        (await api.createExperience(entry, token: 'example')).id,
        entry.id,
      );
    },
  );
}
