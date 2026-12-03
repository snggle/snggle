import 'package:flutter_test/flutter_test.dart';
import 'package:snggle/infra/exceptions/child_key_not_found_exception.dart';
import 'package:snggle/infra/exceptions/invalid_filesystem_path_exception.dart';
import 'package:snggle/infra/managers/filesystem_storage/filesystem_storage_manager.dart';
import 'package:snggle/infra/managers/filesystem_storage/filesystem_storage_root_dir.dart';
import 'package:snggle/shared/models/password_model.dart';
import 'package:snggle/shared/utils/filesystem_path.dart';

import '../../../../utils/database_mock.dart';
import '../../../../utils/test_database.dart';

void main() {
  final TestDatabase testDatabase = TestDatabase();
  late FilesystemStorageManager actualFilesystemStorageManager;

  setUp(() async {
    await testDatabase.init(
      databaseMock: DatabaseMock.testDecryptedFilesystemMock,
      appPasswordModel: PasswordModel.fromPlaintext('1111'),
    );

    actualFilesystemStorageManager = FilesystemStorageManager(filesystemStorageRootDir: FilesystemStorageRootDir.test);
  });

  group('Tests of FilesystemStorageManager.read()', () {
    test('Should [throw InvalidFilesystemPathException] if [file path EXISTS] (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.read(FilesystemPath.fromString('vaults')),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [return file content] if [file path EXISTS] (2nd depth)', () async {
      // Act
      String actualFileContent = await actualFilesystemStorageManager.read(FilesystemPath.fromString('vaults/id3'));

      // Assert
      String expectedFileContent = 'odszyfrowanawartoscdlasecretowwplikuid3.snggle';

      expect(actualFileContent, expectedFileContent);
    });

    test('Should [return file content] if [file path EXISTS] (3rd depth)', () async {
      // Act
      String actualFileContent = await actualFilesystemStorageManager.read(
        FilesystemPath.fromString('vaults/id1/id2'),
      );

      // Assert
      String expectedFileContent = 'odszyfrowanawartoscdlasecretowwplikuid2.snggle';

      expect(actualFileContent, expectedFileContent);
    });

    test('Should [throw InvalidFilesystemPathException] if [file path NOT EXISTS] (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.read(FilesystemPath.fromString('not_existing_path')),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [throw ChildKeyNotFoundException] if [file path NOT EXISTS] (2nd depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.read(FilesystemPath.fromString('vaults/not_existing_path')),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });

    test('Should [throw ChildKeyNotFoundException] if [file path NOT EXISTS] (3rd depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.read(FilesystemPath.fromString('vaults/id1/not_existing_path')),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });
  });

  group('Tests of FilesystemStorageManager.write()', () {
    test('Should [throw InvalidFilesystemPathException] if [file path EXISTS] in filesystem storage (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.write(
          FilesystemPath.fromString('vaults'),
          'updated_value',
        ),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [UPDATE file content] if [file path EXISTS] in filesystem storage (2nd depth)', () async {
      // Act
      await actualFilesystemStorageManager.write(
        FilesystemPath.fromString('vaults/id1'),
        'updated_value',
      );

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1': <String, dynamic>{
            'id2.snggle': 'odszyfrowanawartoscdlasecretowwplikuid2.snggle',
          },
          'id1.snggle': 'updated_value',
          'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [UPDATE file content] if [file path EXISTS] in filesystem storage (3rd depth)', () async {
      // Act
      await actualFilesystemStorageManager.write(
        FilesystemPath.fromString('vaults/id1/id2'),
        'updated_value',
      );

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1': <String, dynamic>{
            'id2.snggle': 'updated_value',
          },
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
          'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [throw InvalidFilesystemPathException] if [file path NOT EXISTS] in filesystem storage (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.write(
          FilesystemPath.fromString('not_existing_path'),
          'new_value',
        ),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [SAVE file] if [file path NOT EXIST] in filesystem storage (2nd depth)', () async {
      // Act
      await actualFilesystemStorageManager.write(
        FilesystemPath.fromString('vaults/id4'),
        'new_value',
      );

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1': <String, dynamic>{
            'id2.snggle': 'odszyfrowanawartoscdlasecretowwplikuid2.snggle',
          },
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
          'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
          'id4.snggle': 'new_value',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [SAVE file] if [file path NOT EXIST] in filesystem storage (3rd depth)', () async {
      // Act
      await actualFilesystemStorageManager.write(
        FilesystemPath.fromString('vaults/id1/id4'),
        'new_value',
      );

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
          'id1': <String, dynamic>{'id4.snggle': 'new_value', 'id2.snggle': 'odszyfrowanawartoscdlasecretowwplikuid2.snggle'},
          'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });
  });

  group('Tests of FilesystemStorageManager.move()', () {
    test('Should [throw InvalidFilesystemPathException] if [file path EXIST] in filesystem storage (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.move(
          FilesystemPath.fromString('vaults'),
          FilesystemPath.fromString('vaults/id1'),
        ),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [UPDATE file path] if [file path EXISTS] in filesystem storage (2nd depth)', () async {
      // Act
      await actualFilesystemStorageManager.move(
        FilesystemPath.fromString('vaults/id3'),
        FilesystemPath.fromString('vaults/id1/id3'),
      );

      // Output is always a random string because AES changes the initialization vector with Random Secure
      // and we cannot match the hardcoded expected result. That's why we check whether it is possible to decode database value
      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1': <String, dynamic>{
            'id2.snggle': 'odszyfrowanawartoscdlasecretowwplikuid2.snggle',
            'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
          },
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [UPDATE file path] if [file path EXISTS] in filesystem storage (3rd depth)', () async {
      // Act
      await actualFilesystemStorageManager.move(
        FilesystemPath.fromString('vaults/id1/id2'),
        FilesystemPath.fromString('vaults/id2'),
      );

      // Output is always a random string because AES changes the initialization vector with Random Secure
      // and we cannot match the hardcoded expected result. That's why we check whether it is possible to decode database value
      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id2.snggle': 'odszyfrowanawartoscdlasecretowwplikuid2.snggle',
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
          'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [throw InvalidFilesystemPathException] if [file path NOT EXIST] in filesystem storage (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.move(
          FilesystemPath.fromString('not_existing_path'),
          FilesystemPath.fromString('vaults/not_existing_path'),
        ),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [throw ChildKeyNotFoundException] if [file path NOT EXIST] in filesystem storage (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.move(
          FilesystemPath.fromString('vaults/not_existing_path'),
          FilesystemPath.fromString('vaults/id1/not_existing_path'),
        ),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });

    test('Should [throw ChildKeyNotFoundException] if [file path NOT EXIST] in filesystem storage (2nd depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.move(
          FilesystemPath.fromString('vaults/id1/not_existing_path'),
          FilesystemPath.fromString('vaults/not_existing_path'),
        ),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });
  });

  group('Tests of FilesystemStorageManager.delete()', () {
    test('Should [throw InvalidFilesystemPathException] if [file path EXIST] in filesystem storage (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults')),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [DELETE file] if [file path EXISTS] in filesystem storage (2nd depth)', () async {
      // Act
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id3'));

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1': <String, dynamic>{
            'id2.snggle': 'odszyfrowanawartoscdlasecretowwplikuid2.snggle',
          },
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [DELETE file] if [file path EXISTS] in filesystem storage (3rd depth)', () async {
      // Act
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id1/id2'));

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
          'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [DELETE vaults root file] if [vaults directory becomes EMPTY]', () async {
      // Act
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id1'));
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id1/id2'));
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id3'));

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [throw InvalidFilesystemPathException] if [file path NOT EXIST] in filesystem storage (1st depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.delete(FilesystemPath.fromString('not_existing_path')),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [throw ChildKeyNotFoundException] if [file path NOT EXIST] in filesystem storage (2nd depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/not_existing_path')),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });

    test('Should [DELETE vaults tab folder] if [vaults directory becomes EMPTY]', () async {
      // Act
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id1'));
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id1/id2'));
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id3'));

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [DELETE entries tab folder] if [entries directory becomes EMPTY]', () async {
      // Act
      await actualFilesystemStorageManager.delete(FilesystemPath.fromString('entries/id4'));

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'vaults': <String, dynamic>{
          'id1': <String, dynamic>{
            'id2.snggle': 'odszyfrowanawartoscdlasecretowwplikuid2.snggle',
          },
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
          'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test(
      'Should [DELETE vaults, entries and test (filesystem_storage equivalent) directories] if [vaults, entries and test directories become EMPTY]',
      () async {
        // Act
        await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id1'));
        await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id1/id2'));
        await actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id3'));
        await actualFilesystemStorageManager.delete(FilesystemPath.fromString('entries/id4'));

        Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: '');

        // Assert
        Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{};

        expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
      },
    );

    test('Should [throw ChildKeyNotFoundException] if [file path NOT EXIST] in filesystem storage (3rd depth)', () async {
      // Assert
      expect(
        () => actualFilesystemStorageManager.delete(FilesystemPath.fromString('vaults/id1/not_existing_path')),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });
  });

  test('Should [REPLACE destination file] if [destination file path EXISTS]', () async {
    // Arrange
    FilesystemPath previousFilesystemPath = FilesystemPath.fromString('vaults/id3');
    FilesystemPath newFilesystemPath = FilesystemPath.fromString('vaults/id1');
    String expectedFileContent = await actualFilesystemStorageManager.read(previousFilesystemPath);

    // Act
    await actualFilesystemStorageManager.move(previousFilesystemPath, newFilesystemPath);

    // Assert
    expect(await actualFilesystemStorageManager.exists(previousFilesystemPath), false);
    expect(await actualFilesystemStorageManager.read(newFilesystemPath), expectedFileContent);
    expect(await actualFilesystemStorageManager.exists(FilesystemPath.fromString('vaults/id1/id2')), true);
  });

  test('Should [throw InvalidFilesystemPathException] if [destination file path INVALID]', () async {
    // Arrange
    Map<String, dynamic> expectedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

    // Act & Assert
    await expectLater(
      actualFilesystemStorageManager.move(
        FilesystemPath.fromString('vaults/id1'),
        FilesystemPath.fromString('vaults'),
      ),
      throwsA(isA<InvalidFilesystemPathException>()),
    );

    expect(testDatabase.readRawFilesystem(path: 'test'), expectedFilesystemStructure);
  });
  group('Tests of FilesystemStorageManager.deleteIfExists()', () {
    test('Should [throw InvalidFilesystemPathException] if [file path INVALID]', () async {
      // Assert
      await expectLater(
        actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults')),
        throwsA(isA<InvalidFilesystemPathException>()),
      );
    });

    test('Should [DELETE file] if [file path EXISTS] in filesystem storage (2nd depth)', () async {
      // Act
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults/id3'));

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1': <String, dynamic>{
            'id2.snggle': 'odszyfrowanawartoscdlasecretowwplikuid2.snggle',
          },
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [DELETE file] if [file path EXISTS] in filesystem storage (3rd depth)', () async {
      // Act
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults/id1/id2'));

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
        'vaults': <String, dynamic>{
          'id1.snggle': 'odszyfrowanawartoscdlasecretowwplikuid1.snggle',
          'id3.snggle': 'odszyfrowanawartoscdlasecretowwplikuid3.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [DELETE vaults tab folder] if [vaults directory becomes EMPTY]', () async {
      // Act
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults/id1'));
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults/id1/id2'));
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults/id3'));

      Map<String, dynamic> actualUpdatedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Assert
      Map<String, dynamic> expectedUpdatedFilesystemStructure = <String, dynamic>{
        'entries': <String, dynamic>{
          'id4.snggle': 'odszyfrowanawartoscdlasecretowwplikuid4.snggle',
        },
      };

      expect(actualUpdatedFilesystemStructure, expectedUpdatedFilesystemStructure);
    });

    test('Should [DELETE storage root] if [all files are DELETED]', () async {
      // Act
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults/id1'));
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults/id1/id2'));
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('vaults/id3'));
      await actualFilesystemStorageManager.deleteIfExists(FilesystemPath.fromString('entries/id4'));

      // Assert
      Map<String, dynamic> actualFilesystemStructure = testDatabase.readRawFilesystem(path: '');

      expect(actualFilesystemStructure, <String, dynamic>{});
    });

    test('Should [NOT MODIFY filesystem storage] if [file path NOT EXISTS] (2nd depth)', () async {
      // Arrange
      FilesystemPath actualFilesystemPath = FilesystemPath.fromString('vaults/not_existing_path');
      Map<String, dynamic> expectedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Act
      await actualFilesystemStorageManager.deleteIfExists(actualFilesystemPath);

      // Assert
      Map<String, dynamic> actualFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      expect(actualFilesystemStructure, expectedFilesystemStructure);
    });

    test('Should [NOT MODIFY filesystem storage] if [file path NOT EXISTS] (3rd depth)', () async {
      // Arrange
      FilesystemPath actualFilesystemPath = FilesystemPath.fromString('vaults/id1/not_existing_path');
      Map<String, dynamic> expectedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Act
      await actualFilesystemStorageManager.deleteIfExists(actualFilesystemPath);

      // Assert
      Map<String, dynamic> actualFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      expect(actualFilesystemStructure, expectedFilesystemStructure);
    });

    test('Should [NOT MODIFY filesystem storage] if [file path NOT EXISTS] (parent directory NOT EXISTS)', () async {
      // Arrange
      FilesystemPath actualFilesystemPath = FilesystemPath.fromString('vaults/not_existing_path/id2');
      Map<String, dynamic> expectedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Act
      await actualFilesystemStorageManager.deleteIfExists(actualFilesystemPath);

      // Assert
      Map<String, dynamic> actualFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      expect(actualFilesystemStructure, expectedFilesystemStructure);
    });

    test('Should [NOT throw exception] if [file was already DELETED]', () async {
      // Arrange
      FilesystemPath actualFilesystemPath = FilesystemPath.fromString('entries/id4');
      await actualFilesystemStorageManager.deleteIfExists(actualFilesystemPath);

      Map<String, dynamic> expectedFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      // Act
      await actualFilesystemStorageManager.deleteIfExists(actualFilesystemPath);

      // Assert
      Map<String, dynamic> actualFilesystemStructure = testDatabase.readRawFilesystem(path: 'test');

      expect(actualFilesystemStructure, expectedFilesystemStructure);
    });
  });

  tearDown(testDatabase.close);
}
