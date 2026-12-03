import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:snggle/config/locator.dart';
import 'package:snggle/config/predefined_network_templates.dart';
import 'package:snggle/infra/entities/vault_entity/vault_entity.dart';
import 'package:snggle/infra/exceptions/child_key_not_found_exception.dart';
import 'package:snggle/infra/managers/filesystem_storage/filesystem_storage_root_dir.dart';
import 'package:snggle/infra/managers/filesystem_storage/filesystem_storage_tab_dir.dart';
import 'package:snggle/infra/managers/isar_database_manager.dart';
import 'package:snggle/infra/repositories/secrets_repository.dart';
import 'package:snggle/infra/services/vaults_service.dart';
import 'package:snggle/shared/models/a_list_item_model.dart';
import 'package:snggle/shared/models/groups/group_model.dart';
import 'package:snggle/shared/models/groups/network_group_model.dart';
import 'package:snggle/shared/models/password_model.dart';
import 'package:snggle/shared/models/vaults/vault_model.dart';
import 'package:snggle/shared/utils/filesystem_path.dart';

import '../../../utils/database_mock.dart';
import '../../../utils/test_database.dart';

void main() {
  final TestDatabase testDatabase = TestDatabase();

  setUp(() async {
    await testDatabase.init(appPasswordModel: PasswordModel.fromPlaintext('1111'));
  });

  group('Tests of VaultsService.getAllByParentPath()', () {
    test('Should [return List of VaultModel] if [given path HAS VALUES] (firstLevelBool == TRUE)', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      List<VaultModel> actualVaultModelList =
      await globalLocator<VaultsService>().getAllByParentPath(
          FilesystemPath.fromString(FilesystemStorageTabDir.vaults.name), firstLevelBool: true);

      // Assert
      List<VaultModel> expectedVaultModelList = <VaultModel>[
        VaultModel(
          id: 1,
          encryptedBool: false,
          pinnedBool: false,
          index: 0,
          filesystemPath: FilesystemPath.fromString('vaults/vault1'),
          fingerprint: '2429747484',
          name: 'VAULT 1',
          listItemsPreview: <AListItemModel>[
            // @formatter:off
            GroupModel(id: 2, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/group2'), name: 'NETWORKS GROUP 1', listItemsPreview: <AListItemModel>[]),
            NetworkGroupModel(id: 1, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network1'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum1'),
            NetworkGroupModel(id: 7, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network7'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum7'),
            NetworkGroupModel(id: 9, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network9'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum9'),
            NetworkGroupModel(id: 10, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network10'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.solana, name: 'Solana1'),
            // @formatter:on
          ],
        ),
        VaultModel(
          id: 2,
          encryptedBool: false,
          pinnedBool: false,
          index: 1,
          filesystemPath: FilesystemPath.fromString('vaults/vault2'),
          fingerprint: '2619341544',
          name: 'VAULT 2',
          listItemsPreview: <AListItemModel>[
            // @formatter:off
            NetworkGroupModel(id: 2, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault2/network2'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum2'),
            // @formatter:on
          ],
        ),
        VaultModel(
          id: 3,
          encryptedBool: false,
          pinnedBool: false,
          index: 2,
          filesystemPath: FilesystemPath.fromString('vaults/vault3'),
          fingerprint: '405998762',
          name: 'VAULT 3',
          listItemsPreview: <AListItemModel>[
            // @formatter:off
            NetworkGroupModel(id: 3, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault3/network3'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum3'),
            // @formatter:on
          ],
        ),
      ];

      expect(actualVaultModelList, expectedVaultModelList);
    });

    test('Should [return List of VaultModel] if [given path HAS VALUES] (firstLevelBool == FALSE)', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      List<VaultModel> actualVaultModelList =
      await globalLocator<VaultsService>().getAllByParentPath(const FilesystemPath.empty(), firstLevelBool: false);

      // Assert
      List<VaultModel> expectedVaultModelList = <VaultModel>[
        VaultModel(
          id: 1,
          encryptedBool: false,
          pinnedBool: false,
          index: 0,
          filesystemPath: FilesystemPath.fromString('vaults/vault1'),
          fingerprint: '2429747484',
          name: 'VAULT 1',
          listItemsPreview: <AListItemModel>[
            // @formatter:off
            GroupModel(id: 2, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/group2'), name: 'NETWORKS GROUP 1', listItemsPreview: <AListItemModel>[]),
            NetworkGroupModel(id: 1, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network1'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum1'),
            NetworkGroupModel(id: 7, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network7'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum7'),
            NetworkGroupModel(id: 9, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network9'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum9'),
            NetworkGroupModel(id: 10, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network10'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.solana, name: 'Solana1'),
            // @formatter:on
          ],
        ),
        VaultModel(
          id: 2,
          encryptedBool: false,
          pinnedBool: false,
          index: 1,
          filesystemPath: FilesystemPath.fromString('vaults/vault2'),
          fingerprint: '2619341544',
          name: 'VAULT 2',
          listItemsPreview: <AListItemModel>[
            // @formatter:off
            NetworkGroupModel(id: 2, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault2/network2'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum2'),
            // @formatter:on
          ],
        ),
        VaultModel(
          id: 3,
          encryptedBool: false,
          pinnedBool: false,
          index: 2,
          filesystemPath: FilesystemPath.fromString('vaults/vault3'),
          fingerprint: '405998762',
          name: 'VAULT 3',
          listItemsPreview: <AListItemModel>[
            // @formatter:off
            NetworkGroupModel(id: 3, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault3/network3'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum3'),
            // @formatter:on
          ],
        ),
        VaultModel(
          id: 4,
          encryptedBool: false,
          pinnedBool: false,
          index: 3,
          filesystemPath: FilesystemPath.fromString('vaults/group1/vault4'),
          fingerprint: '1024969286',
          name: 'VAULT 4',
          listItemsPreview: <AListItemModel>[
            // @formatter:off
            NetworkGroupModel(id: 4, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/group1/vault4/network4'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum4'),
            // @formatter:on
          ],
        ),
        VaultModel(
          id: 5,
          encryptedBool: false,
          pinnedBool: false,
          index: 4,
          filesystemPath: FilesystemPath.fromString('vaults/group1/vault5'),
          fingerprint: '1980042394',
          name: 'VAULT 5',
          listItemsPreview: <AListItemModel>[
            // @formatter:off
            NetworkGroupModel(id: 5, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/group1/vault5/network5'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum5'),
            // @formatter:on
          ],
        ),
      ];

      expect(actualVaultModelList, expectedVaultModelList);
    });

    test('Should [return EMPTY list] if [given path is EMPTY] (firstLevelBool == TRUE)', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);
      FilesystemPath actualFilesystemPath = FilesystemPath.fromString('vaults/not_existing_path');

      // Act
      List<VaultModel> actualVaultModelList = await globalLocator<VaultsService>().getAllByParentPath(actualFilesystemPath, firstLevelBool: true);

      // Assert
      List<VaultModel> expectedVaultModelList = <VaultModel>[];

      expect(actualVaultModelList, expectedVaultModelList);
    });

    test('Should [return EMPTY list] if [given path is EMPTY] (firstLevelBool == FALSE)', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);
      FilesystemPath actualFilesystemPath = FilesystemPath.fromString('vaults/not_existing_path');

      // Act
      List<VaultModel> actualVaultModelList = await globalLocator<VaultsService>().getAllByParentPath(actualFilesystemPath, firstLevelBool: false);

      // Assert
      List<VaultModel> expectedVaultModelList = <VaultModel>[];

      expect(actualVaultModelList, expectedVaultModelList);
    });
  });

  group('Tests of VaultsService.getById()', () {
    test('Should [return VaultModel] if [vault EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      VaultModel actualVaultModel = await globalLocator<VaultsService>().getById(1);

      // Assert
      VaultModel expectedVaultModel = VaultModel(
        id: 1,
        encryptedBool: false,
        pinnedBool: false,
        index: 0,
        filesystemPath: FilesystemPath.fromString('vaults/vault1'),
        fingerprint: '2429747484',
        name: 'VAULT 1',
        listItemsPreview: <AListItemModel>[
          // @formatter:off
          GroupModel(id: 2, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/group2'), name: 'NETWORKS GROUP 1', listItemsPreview: <AListItemModel>[]),
          NetworkGroupModel(id: 1, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network1'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum1'),
          NetworkGroupModel(id: 7, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network7'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum7'),
          NetworkGroupModel(id: 9, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network9'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum9'),
          NetworkGroupModel(id: 10, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network10'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.solana, name: 'Solana1'),
          // @formatter:on
        ],
      );

      expect(actualVaultModel, expectedVaultModel);
    });

    test('Should [throw ChildKeyNotFoundException] if [vault NOT EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Assert
      expect(
            () => globalLocator<VaultsService>().getById(99999),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });
  });

  group('Tests of VaultsService.move()', () {
    test('Should [MOVE vault] if [vault EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      await globalLocator<VaultsService>().move(
        VaultModel(
          id: 1,
          encryptedBool: false,
          pinnedBool: false,
          index: 0,
          filesystemPath: FilesystemPath.fromString('vaults/vault1'),
          fingerprint: '2429747484',
          name: 'VAULT 1',
          listItemsPreview: <AListItemModel>[],
        ),
        FilesystemPath.fromString('vaults/new/path/vault1'),
      );

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[
        // @formatter:off
        const VaultEntity(id: 1, encryptedBool: false, pinnedBool: false, index: 0, filesystemPathString: 'vaults/new/path/vault1', fingerprint: '2429747484', name: 'VAULT 1'),
        const VaultEntity(id: 2, encryptedBool: false, pinnedBool: false, index: 1, filesystemPathString: 'vaults/vault2', fingerprint: '2619341544', name: 'VAULT 2'),
        const VaultEntity(id: 3, encryptedBool: false, pinnedBool: false, index: 2, filesystemPathString: 'vaults/vault3', fingerprint: '405998762', name: 'VAULT 3'),
        const VaultEntity(id: 4, encryptedBool: false, pinnedBool: false, index: 3, filesystemPathString: 'vaults/group1/vault4', fingerprint: '1024969286', name: 'VAULT 4'),
        const VaultEntity(id: 5, encryptedBool: false, pinnedBool: false, index: 4, filesystemPathString: 'vaults/group1/vault5', fingerprint: '1980042394', name: 'VAULT 5')
        // @formatter:on
      ];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
    });
  });

  group('Tests of VaultsService.moveAllByParentPath()', () {
    test('Should [MOVE vaults] starting with given path', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      await globalLocator<VaultsService>().moveAllByParentPath(
        FilesystemPath.fromString('vaults/group1'),
        FilesystemPath.fromString('vaults/new/path/group1'),
      );

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[
        // @formatter:off
        const VaultEntity(id: 1, encryptedBool: false, pinnedBool: false, index: 0, filesystemPathString: 'vaults/vault1', fingerprint: '2429747484', name: 'VAULT 1'),
        const VaultEntity(id: 2, encryptedBool: false, pinnedBool: false, index: 1, filesystemPathString: 'vaults/vault2', fingerprint: '2619341544', name: 'VAULT 2'),
        const VaultEntity(id: 3, encryptedBool: false, pinnedBool: false, index: 2, filesystemPathString: 'vaults/vault3', fingerprint: '405998762', name: 'VAULT 3'),
        const VaultEntity(id: 4, encryptedBool: false, pinnedBool: false, index: 3, filesystemPathString: 'vaults/new/path/group1/vault4', fingerprint: '1024969286', name: 'VAULT 4'),
        const VaultEntity(id: 5, encryptedBool: false, pinnedBool: false, index: 4, filesystemPathString: 'vaults/new/path/group1/vault5', fingerprint: '1980042394', name: 'VAULT 5')
        // @formatter:on
      ];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
    });
  });

  group('Tests of VaultsService.save()', () {
    test('Should [UPDATE vault] if [vault EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      VaultModel newVaultModel = VaultModel(
        id: 1,
        encryptedBool: true,
        pinnedBool: true,
        index: 0,
        filesystemPath: FilesystemPath.fromString('vaults/vault1'),
        fingerprint: '2429747484',
        name: 'UPDATED VAULT 1',
        listItemsPreview: <AListItemModel>[],
      );

      // Act
      await globalLocator<VaultsService>().save(newVaultModel);

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[
        // @formatter:off
        const VaultEntity(id: 1, encryptedBool: true, pinnedBool: true, index: 0, filesystemPathString: 'vaults/vault1', fingerprint: '2429747484', name: 'UPDATED VAULT 1'),
        const VaultEntity(id: 2, encryptedBool: false, pinnedBool: false, index: 1, filesystemPathString: 'vaults/vault2', fingerprint: '2619341544', name: 'VAULT 2'),
        const VaultEntity(id: 3, encryptedBool: false, pinnedBool: false, index: 2, filesystemPathString: 'vaults/vault3', fingerprint: '405998762', name: 'VAULT 3'),
        const VaultEntity(id: 4, encryptedBool: false, pinnedBool: false, index: 3, filesystemPathString: 'vaults/group1/vault4', fingerprint: '1024969286', name: 'VAULT 4'),
        const VaultEntity(id: 5, encryptedBool: false, pinnedBool: false, index: 4, filesystemPathString: 'vaults/group1/vault5', fingerprint: '1980042394', name: 'VAULT 5')
        // @formatter:on
      ];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
    });

    test('Should [SAVE vault] if [vault NOT EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      VaultModel actualNewVaultModel = VaultModel(
        id: 999999,
        encryptedBool: true,
        pinnedBool: true,
        index: 999999,
        filesystemPath: FilesystemPath.fromString('vaults/vault999999'),
        fingerprint: 'NEW_FINGERPRINT',
        name: 'NEW VAULT 1',
        listItemsPreview: <AListItemModel>[],
      );

      // Act
      await globalLocator<VaultsService>().save(actualNewVaultModel);

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[
        // @formatter:off
        const VaultEntity(id: 1, encryptedBool: false, pinnedBool: false, index: 0, filesystemPathString: 'vaults/vault1', fingerprint: '2429747484', name: 'VAULT 1'),
        const VaultEntity(id: 2, encryptedBool: false, pinnedBool: false, index: 1, filesystemPathString: 'vaults/vault2', fingerprint: '2619341544', name: 'VAULT 2'),
        const VaultEntity(id: 3, encryptedBool: false, pinnedBool: false, index: 2, filesystemPathString: 'vaults/vault3', fingerprint: '405998762', name: 'VAULT 3'),
        const VaultEntity(id: 4, encryptedBool: false, pinnedBool: false, index: 3, filesystemPathString: 'vaults/group1/vault4', fingerprint: '1024969286', name: 'VAULT 4'),
        const VaultEntity(id: 5, encryptedBool: false, pinnedBool: false, index: 4, filesystemPathString: 'vaults/group1/vault5', fingerprint: '1980042394', name: 'VAULT 5'),
        const VaultEntity(id: 999999, encryptedBool: true, pinnedBool: true, index: 999999, filesystemPathString: 'vaults/vault999999', fingerprint: 'NEW_FINGERPRINT', name: 'NEW VAULT 1')
        // @formatter:on
      ];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
    });
  });

  group('Tests of VaultsService.saveAll()', () {
    test('Should [UPDATE vaults] if [vaults EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      List<VaultModel> actualVaultsToUpdate = <VaultModel>[
        // @formatter:off
        VaultModel(id: 1, encryptedBool: true, pinnedBool: true, index: 0, filesystemPath: FilesystemPath.fromString('vaults/vault1'), fingerprint: '2429747484', name: 'UPDATED VAULT 1', listItemsPreview: <AListItemModel>[]),
        VaultModel(id: 2, encryptedBool: true, pinnedBool: true, index: 1, filesystemPath: FilesystemPath.fromString('vaults/vault2'), fingerprint: '2619341544', name: 'UPDATED VAULT 2', listItemsPreview: <AListItemModel>[]),
        // @formatter:on
      ];

      // Act
      await globalLocator<VaultsService>().saveAll(actualVaultsToUpdate);

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[
        // @formatter:off
        const VaultEntity(id: 1, encryptedBool: true, pinnedBool: true, index: 0, filesystemPathString: 'vaults/vault1', fingerprint: '2429747484', name: 'UPDATED VAULT 1'),
        const VaultEntity(id: 2, encryptedBool: true, pinnedBool: true, index: 1, filesystemPathString: 'vaults/vault2', fingerprint: '2619341544', name: 'UPDATED VAULT 2'),
        const VaultEntity(id: 3, encryptedBool: false, pinnedBool: false, index: 2, filesystemPathString: 'vaults/vault3', fingerprint: '405998762', name: 'VAULT 3'),
        const VaultEntity(id: 4, encryptedBool: false, pinnedBool: false, index: 3, filesystemPathString: 'vaults/group1/vault4', fingerprint: '1024969286', name: 'VAULT 4'),
        const VaultEntity(id: 5, encryptedBool: false, pinnedBool: false, index: 4, filesystemPathString: 'vaults/group1/vault5', fingerprint: '1980042394', name: 'VAULT 5')
        // @formatter:on
      ];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
    });

    test('Should [SAVE vaults] if [vaults NOT EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      List<VaultModel> actualVaultsToUpdate = <VaultModel>[
        // @formatter:off
        VaultModel(id: 99998, encryptedBool: true, pinnedBool: true, index: 99998, filesystemPath: FilesystemPath.fromString('vaults/vault99998'), fingerprint: '', name: 'NEW VAULT 1', listItemsPreview: <AListItemModel>[]),
        VaultModel(id: 99999, encryptedBool: true, pinnedBool: true, index: 99999, filesystemPath: FilesystemPath.fromString('vaults/vault99999'), fingerprint: '', name: 'NEW VAULT 2', listItemsPreview: <AListItemModel>[]),
        // @formatter:on
      ];

      // Act
      await globalLocator<VaultsService>().saveAll(actualVaultsToUpdate);

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[
        // @formatter:off
        const VaultEntity(id: 1, encryptedBool: false, pinnedBool: false, index: 0, filesystemPathString: 'vaults/vault1', fingerprint: '2429747484', name: 'VAULT 1'),
        const VaultEntity(id: 2, encryptedBool: false, pinnedBool: false, index: 1, filesystemPathString: 'vaults/vault2', fingerprint: '2619341544', name: 'VAULT 2'),
        const VaultEntity(id: 3, encryptedBool: false, pinnedBool: false, index: 2, filesystemPathString: 'vaults/vault3', fingerprint: '405998762', name: 'VAULT 3'),
        const VaultEntity(id: 4, encryptedBool: false, pinnedBool: false, index: 3, filesystemPathString: 'vaults/group1/vault4', fingerprint: '1024969286', name: 'VAULT 4'),
        const VaultEntity(id: 5, encryptedBool: false, pinnedBool: false, index: 4, filesystemPathString: 'vaults/group1/vault5', fingerprint: '1980042394', name: 'VAULT 5'),
        const VaultEntity(id: 99998, encryptedBool: true, pinnedBool: true, index: 99998, filesystemPathString: 'vaults/vault99998', fingerprint: '', name: 'NEW VAULT 1'),
        const VaultEntity(id: 99999, encryptedBool: true, pinnedBool: true, index: 99999, filesystemPathString: 'vaults/vault99999', fingerprint: '', name: 'NEW VAULT 2'),
        // @formatter:on
      ];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
    });
  });

  group('Tests of VaultsService.deleteAllByParentPath()', () {
    test('Should [REMOVE vaults] if [vaults with path EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      await globalLocator<VaultsService>().deleteAllByParentPath(FilesystemPath.fromString('vaults/group1'));

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[
        // @formatter:off
        const VaultEntity(id: 1, encryptedBool: false, pinnedBool: false, index: 0, filesystemPathString: 'vaults/vault1', fingerprint: '2429747484', name: 'VAULT 1'),
        const VaultEntity(id: 2, encryptedBool: false, pinnedBool: false, index: 1, filesystemPathString: 'vaults/vault2', fingerprint: '2619341544', name: 'VAULT 2'),
        const VaultEntity(id: 3, encryptedBool: false, pinnedBool: false, index: 2, filesystemPathString: 'vaults/vault3', fingerprint: '405998762', name: 'VAULT 3'),
        // @formatter:on
      ];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
    });

    test('Should [REMOVE ALL vaults] if [path EMPTY]', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      await globalLocator<VaultsService>().deleteAllByParentPath(const FilesystemPath.empty());

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
    });
  });

  group('Tests of VaultsService.deleteById()', () {
    test('Should [REMOVE vault] if [vault EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      FilesystemPath actualFilesystemPath = FilesystemPath.fromString('vaults/vault1');
      FilesystemPath otherFilesystemPath = FilesystemPath.fromString('vaults/vault2');

      String expectedOtherSecrets = await globalLocator<SecretsRepository>().getEncrypted(otherFilesystemPath);

      expect(await globalLocator<SecretsRepository>().getEncrypted(actualFilesystemPath), isNotEmpty);

      // Act
      await globalLocator<VaultsService>().deleteById(1);

      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      // Assert
      List<VaultEntity> expectedVaultsDatabaseValue = <VaultEntity>[
        // @formatter:off
        const VaultEntity(id: 2, encryptedBool: false, pinnedBool: false, index: 1, filesystemPathString: 'vaults/vault2', fingerprint: '2619341544', name: 'VAULT 2'),
        const VaultEntity(id: 3, encryptedBool: false, pinnedBool: false, index: 2, filesystemPathString: 'vaults/vault3', fingerprint: '405998762', name: 'VAULT 3'),
        const VaultEntity(id: 4, encryptedBool: false, pinnedBool: false, index: 3, filesystemPathString: 'vaults/group1/vault4', fingerprint: '1024969286', name: 'VAULT 4'),
        const VaultEntity(id: 5, encryptedBool: false, pinnedBool: false, index: 4, filesystemPathString: 'vaults/group1/vault5', fingerprint: '1980042394', name: 'VAULT 5'),
        // @formatter:on
      ];

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);

      await expectLater(
        globalLocator<SecretsRepository>().getEncrypted(actualFilesystemPath),
        throwsA(isA<ChildKeyNotFoundException>()),
      );

      expect(await globalLocator<SecretsRepository>().getEncrypted(otherFilesystemPath), expectedOtherSecrets);
    });

    test('Should [REMOVE vault] if [vault EXISTS] in database and [secrets NOT EXISTS]', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      FilesystemPath actualFilesystemPath = FilesystemPath.fromString('vaults/vault99999');

      List<VaultEntity> expectedVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      Map<String, dynamic> expectedFilesystemStructure = testDatabase.readRawFilesystem(
        path: FilesystemStorageRootDir.filesystem_storage.name,
      );

      int actualVaultId = await globalLocator<VaultsService>().save(
        VaultModel(
          id: 99999,
          encryptedBool: false,
          pinnedBool: false,
          index: 5,
          filesystemPath: actualFilesystemPath,
          fingerprint: 'NEW_FINGERPRINT',
          name: 'EMPTY VAULT',
          listItemsPreview: <AListItemModel>[],
        ),
      );

      VaultModel actualVaultModel = await globalLocator<VaultsService>().getById(actualVaultId);

      expect(actualVaultModel.filesystemPath, actualFilesystemPath);
      expect(actualVaultModel.listItemsPreview, isEmpty);

      await expectLater(
        globalLocator<SecretsRepository>().getEncrypted(actualFilesystemPath),
        throwsA(isA<ChildKeyNotFoundException>()),
      );

      // Act
      await globalLocator<VaultsService>().deleteById(actualVaultId);

      // Assert
      List<VaultEntity> actualVaultsDatabaseValue = await globalLocator<IsarDatabaseManager>().perform((Isar isar) {
        return isar.vaults.where().findAll();
      });

      Map<String, dynamic> actualFilesystemStructure = testDatabase.readRawFilesystem(
        path: FilesystemStorageRootDir.filesystem_storage.name,
      );

      expect(actualVaultsDatabaseValue, expectedVaultsDatabaseValue);
      expect(actualFilesystemStructure, expectedFilesystemStructure);
    });

    test('Should [throw ChildKeyNotFoundException] if [vault NOT EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Assert
      expect(
            () => globalLocator<VaultsService>().deleteById(99999),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });
  });

  group('Tests of VaultsService.getDuplicateVault()', () {
    test('Should [return VaultModel] if [fingerprint EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      VaultModel? actualVaultModel = await globalLocator<VaultsService>().getDuplicateVault('2429747484');

      // Assert
      VaultModel expectedVaultModel = VaultModel(
        id: 1,
        encryptedBool: false,
        pinnedBool: false,
        index: 0,
        filesystemPath: FilesystemPath.fromString('vaults/vault1'),
        fingerprint: '2429747484',
        name: 'VAULT 1',
        listItemsPreview: <AListItemModel>[
          // @formatter:off
          GroupModel(id: 2, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/group2'), name: 'NETWORKS GROUP 1', listItemsPreview: <AListItemModel>[]),
          NetworkGroupModel(id: 1, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network1'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum1'),
          NetworkGroupModel(id: 7, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network7'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum7'),
          NetworkGroupModel(id: 9, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network9'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.ethereum, name: 'Ethereum9'),
          NetworkGroupModel(id: 10, encryptedBool: false, pinnedBool: false, filesystemPath: FilesystemPath.fromString('vaults/vault1/network10'), listItemsPreview: <AListItemModel>[], networkTemplateModel: PredefinedNetworkTemplates.solana, name: 'Solana1'),
          // @formatter:on
        ],
      );

      expect(actualVaultModel, expectedVaultModel);
    });

    test('Should [throw ChildKeyNotFoundException] if [fingerprint NOT EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Assert
      expect(
        globalLocator<VaultsService>().getDuplicateVault('Lki3oJlA8rXrJiViEZG3RSqGobYXZ+ki4kGabkZl/rk='),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });
  });

  group('Tests of VaultsService.getLastIndex()', () {
    test('Should [return last vault index] if [database NOT EMPTY]', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      int? actualLastIndex = await globalLocator<VaultsService>().getLastIndex();

      // Assert
      int expectedLastIndex = 4;

      expect(actualLastIndex, expectedLastIndex);
    });

    test('Should [return -1] if [database EMPTY]', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.emptyDatabaseMock);

      // Act
      int? actualLastIndex = await globalLocator<VaultsService>().getLastIndex();

      // Assert
      expect(actualLastIndex, -1);
    });
  });

  group('Tests of VaultsService.updateFilesystemPath()', () {
    test('Should [return updated VaultModel] if [vault EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Act
      VaultModel? actualVaultModel = await globalLocator<VaultsService>().updateFilesystemPath(1, FilesystemPath.fromString('vaults/new/vault/path'));

      // Assert
      VaultModel expectedVaultModel = VaultModel(
        id: 1,
        encryptedBool: false,
        pinnedBool: false,
        index: 0,
        filesystemPath: FilesystemPath.fromString('vaults/new/vault/path/vault1'),
        fingerprint: '2429747484',
        name: 'VAULT 1',
        listItemsPreview: <AListItemModel>[],
      );

      expect(actualVaultModel, expectedVaultModel);
    });

    test('Should [throw ChildKeyNotFoundException] if [vault NOT EXISTS] in database', () async {
      // Arrange
      await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

      // Assert
      expect(
        globalLocator<VaultsService>().updateFilesystemPath(99999, FilesystemPath.fromString('vaults/new/vault/path')),
        throwsA(isA<ChildKeyNotFoundException>()),
      );
    });
  });

  test('Should [return vaults with EMPTY previews] if [previewEmptyBool == TRUE]', () async {
    // Arrange
    await testDatabase.updateDatabaseMock(DatabaseMock.fullDatabaseMock);

    // Act
    List<VaultModel> actualVaultModelList = await globalLocator<VaultsService>().getAllByParentPath(
      FilesystemPath.fromString(FilesystemStorageTabDir.vaults.name),
      firstLevelBool: true,
      previewEmptyBool: true,
    );

    // Assert
    expect(actualVaultModelList.map((VaultModel vaultModel) => vaultModel.id).toList(), <int>[1, 2, 3]);
    expect(actualVaultModelList[0].listItemsPreview, isEmpty);
    expect(actualVaultModelList[1].listItemsPreview, isEmpty);
    expect(actualVaultModelList[2].listItemsPreview, isEmpty);
  });
  tearDownAll(testDatabase.close);
}
