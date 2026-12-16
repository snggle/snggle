import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:snggle/bloc/generic/list/list_state.dart';
import 'package:snggle/bloc/pages/bottom_navigation/entries_wrapper/entry_list_page/entry_list_page_cubit.dart';
import 'package:snggle/config/locator.dart';
import 'package:snggle/infra/exceptions/invalid_master_key_exception.dart';
import 'package:snggle/infra/managers/filesystem_storage/filesystem_storage_tab_dir.dart';
import 'package:snggle/shared/controllers/password_controller.dart';
import 'package:snggle/shared/models/a_list_item_model.dart';
import 'package:snggle/shared/models/entries/entry_model.dart';
import 'package:snggle/shared/models/groups/group_model.dart';
import 'package:snggle/shared/models/password_model.dart';
import 'package:snggle/shared/router/router.gr.dart';
import 'package:snggle/shared/utils/filesystem_path.dart';
import 'package:snggle/views/pages/bottom_navigation/entries_wrapper/entry_list_page/entry_list_item.dart';
import 'package:snggle/views/pages/bottom_navigation/vaults_wrapper/wallet_list_page/wallet_group_list_item.dart';
import 'package:snggle/views/widgets/custom/custom_bottom_navigation_bar/custom_bottom_navigation_bar.dart';
import 'package:snggle/views/widgets/custom/dialog/master_key_dialog.dart';
import 'package:snggle/views/widgets/drag/dragged_item/dragged_item_notifier.dart';
import 'package:snggle/views/widgets/list/horizontal_list_item/horizontal_list_item_animation_wrapper.dart';
import 'package:snggle/views/widgets/list/horizontal_list_item/horizontal_list_item_layout.dart';
import 'package:snggle/views/widgets/list/list_item_actions_wrapper.dart';
import 'package:snggle/views/widgets/list/list_page_scaffold.dart';
import 'package:snggle/views/widgets/list/sliver_page_list.dart';

@RoutePage()
class ReadOnlyEntryListPage extends StatefulWidget {
  const ReadOnlyEntryListPage({super.key});

  @override
  State<StatefulWidget> createState() => _ReadOnlyEntryListPageState();
}

class _ReadOnlyEntryListPageState extends State<ReadOnlyEntryListPage> {
  final String _tabDirName = FilesystemStorageTabDir.entries.name;
  late final FilesystemPath _entriesRootPath = FilesystemPath.fromString(_tabDirName);
  late final String defaultPageTitle = 'PASSWORD MANAGER';
  final DraggedItemNotifier draggedItemNotifier = DraggedItemNotifier();
  late final EntryListPageCubit entryListPageCubit = EntryListPageCubit(
    depth: 0,
    filesystemPath: _entriesRootPath,
    onGroupNavigateBack: globalLocator<PasswordController>().removeByFilesystemPath,
  );

  @override
  void initState() {
    entryListPageCubit.refreshAll();
    super.initState();
  }

  @override
  void dispose() {
    draggedItemNotifier.dispose();
    entryListPageCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListPageScaffold<EntryModel, EntryListPageCubit>(
      defaultPageTitle: defaultPageTitle,
      listCubit: entryListPageCubit,
      bodyBuilder: (BuildContext context, ListState listState) {
        List<AListItemModel> visibleItems = listState.visibleItems
            .where((AListItemModel item) => item is! EntryModel || item.passwordExistsBool)
            .toList();

        bool isEmptyBool = listState.loadingBool == false && visibleItems.isEmpty;

        return CustomScrollView(
          shrinkWrap: listState.loadingBool || isEmptyBool,
          physics: listState.loadingBool || isEmptyBool
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          slivers: <Widget>[
            if (isEmptyBool) ...<Widget>[
              const SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: CustomBottomNavigationBar.contentHeight),
                    child: Text(
                      'There are no entries containing a password.',
                    ),
                  ),
                ),
              ),
            ] else ...<Widget>[
              SliverPageList(
                addButtonVisibleBool: false,
                loadingBool: listState.loadingBool,
                items: visibleItems,
                selectedItems: listState.selectedItems,
                itemBuilder: (AListItemModel listItemModel) {
                  return HorizontalListItemAnimationWrapper(
                    key: Key('item${listItemModel.filesystemPath.fullPath}'),
                    childBuilder: (AnimationController fadeAnimationController, AnimationController slideAnimationController) {
                      return ListItemActionsWrapper<EntryModel, EntryListPageCubit>(
                        readOnlyBool: true,
                        allowItemRenamingBool: entryListPageCubit.canBeRenamedBool(listItemModel),
                        defaultPageTitle: defaultPageTitle,
                        draggedItemNotifier: draggedItemNotifier,
                        listItemSize: HorizontalListItemLayout.listItemSize,
                        listCubit: entryListPageCubit,
                        listItemModel: listItemModel,
                        onNavigate: _navigateToNextPage,
                        selectionPadding: const EdgeInsets.all(5),
                        child: switch (listItemModel) {
                          EntryModel entryModel => EntryListItem(
                            entryModel: entryModel,
                            fadeAnimationController: fadeAnimationController,
                            slideAnimationController: slideAnimationController,
                          ),
                          GroupModel groupModel => WalletGroupListItem(
                            groupModel: groupModel,
                            fadeAnimationController: fadeAnimationController,
                            slideAnimationController: slideAnimationController,
                          ),
                          (_) => const SizedBox(),
                        },
                      );
                    },
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ],
        );
      },
    );
  }

  Future<void> _navigateToNextPage(AListItemModel listItemModel, PasswordModel passwordModel) async {
    if (listItemModel is EntryModel) {
      try {
        await entryListPageCubit.isEntryPasswordValid(listItemModel, passwordModel);
      } on InvalidMasterKeyException {
        if (mounted == false) {
          return;
        }
        await MasterKeyDialog.show(context);
        return;
      }
    }

    globalLocator<PasswordController>().addPassword(passwordModel, listItemModel.filesystemPath);

    if (listItemModel is EntryModel) {
      await AutoRouter.of(context).push<void>(ReadOnlyEntryDetailsRoute(entryModel: listItemModel));

      if (mounted) {
        await entryListPageCubit.refreshAll();
      }
    } else if (listItemModel is GroupModel) {
      await entryListPageCubit.navigateNext(filesystemPath: listItemModel.filesystemPath);
    }
  }
}
