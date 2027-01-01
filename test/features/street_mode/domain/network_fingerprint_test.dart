import 'dart:convert';

import 'package:comprei_no_topo_app/features/street_mode/domain/services/network_fingerprint.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../street_fixture.dart';

void main() {
  String sha(String value) => sha256.convert(utf8.encode(value)).toString();

  test('a impressão é o SHA-256 do design, em hexadecimal', () {
    final mark = NetworkFingerprint.mark(salt, reading())!;
    expect(mark.nameHash, sha('$salt\n$homeName'));
    expect(mark.pointHash, sha('$salt\n$homeName\n$homePoint'));
    expect(mark.pointHash, matches(RegExp(r'^[0-9a-f]{64}$')));
  });

  test('mesmo sal e mesma rede dão o mesmo hash, e outro sal não', () {
    expect(NetworkFingerprint.mark(salt, reading()), homeMark);
    final other = NetworkFingerprint.mark('f' * 32, reading())!;
    expect(other.nameHash, isNot(homeMark.nameHash));
    expect(other.pointHash, isNot(homeMark.pointHash));
  });

  test('o nome com e sem aspas dá o mesmo hash', () {
    expect(
      NetworkFingerprint.mark(salt, reading(name: '"$homeName"')),
      homeMark,
    );
  });

  test('só o par de aspas de fora sai', () {
    String name(String raw) =>
        NetworkFingerprint.mark(salt, reading(name: raw))!.nameHash;
    expect(name('""a""'), sha('$salt\n"a"'));
    expect(name('"a'), sha('$salt\n"a'));
  });

  test('o identificador em maiúsculas dá o mesmo hash', () {
    expect(
      NetworkFingerprint.mark(salt, reading(point: homePoint.toUpperCase())),
      homeMark,
    );
  });

  test(
    'sem nome, sem ponto, com o ponto falso ou sem sal não há impressão',
    () {
      for (final empty in [
        reading(name: null),
        reading(name: ''),
        reading(name: '""'),
        reading(point: null),
        reading(point: ''),
        reading(point: '02:00:00:00:00:00'),
      ]) {
        expect(NetworkFingerprint.mark(salt, empty), isNull);
      }
      expect(NetworkFingerprint.mark('', reading()), isNull);
      expect(NetworkFingerprint.mark(salt, null), isNull);
    },
  );

  group('reconhecimento', () {
    test('ponto cadastrado', () {
      final match = NetworkFingerprint.match([home], homeMark);
      expect(match.trusted, home);
      expect(match.sameName, isNull);
    });

    test('nome certo com ponto novo', () {
      final mark = NetworkFingerprint.mark(salt, reading(point: otherPoint));
      final match = NetworkFingerprint.match([home], mark);
      expect(match.trusted, isNull);
      expect(match.sameName, home);
    });

    test('rede estranha e leitura vazia', () {
      for (final mark in [awayMark, null]) {
        final match = NetworkFingerprint.match([home], mark);
        expect(match.trusted, isNull);
        expect(match.sameName, isNull);
      }
    });
  });

  test('o sal tem 32 hexadecimais e não se repete', () {
    final salts = {for (var i = 0; i < 20; i++) NetworkFingerprint.newSalt()};
    expect(salts, hasLength(20));
    expect(salts, everyElement(matches(RegExp(r'^[0-9a-f]{32}$'))));
  });
}
