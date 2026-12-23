import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/bottom_navigation/entries_wrapper/entry_details_page/entry_details_page_cubit.dart';
import 'package:snggle/bloc/pages/bottom_navigation/entries_wrapper/entry_details_page/entry_details_page_state.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/config/app_icons/app_icons.dart';
import 'package:snggle/shared/models/entries/entry_model.dart';
import 'package:snggle/shared/native/native_autofill_auth.dart';
import 'package:snggle/views/widgets/custom/custom_bottom_navigation_bar/custom_bottom_navigation_bar.dart';
import 'package:snggle/views/widgets/custom/custom_scaffold.dart';
import 'package:snggle/views/widgets/form/entry_form/entry_form.dart';
import 'package:snggle/views/widgets/generic/gradient_scrollbar.dart';
import 'package:snggle/views/widgets/tooltip/bottom_tooltip/bottom_tooltip.dart';
import 'package:snggle/views/widgets/tooltip/bottom_tooltip/bottom_tooltip_item.dart';
import 'package:snggle/views/widgets/tooltip/bottom_tooltip/bottom_tooltip_wrapper.dart';

@RoutePage()
class ReadOnlyEntryDetailsPage extends StatefulWidget {
  final EntryModel entryModel;

  const ReadOnlyEntryDetailsPage({
    required this.entryModel,
    super.key,
  });

  @override
  State<StatefulWidget> createState() => _ReadOnlyEntryDetailsPageState();
}

class _ReadOnlyEntryDetailsPageState extends State<ReadOnlyEntryDetailsPage> {
  final ScrollController scrollController = ScrollController();

  late final EntryDetailsPageCubit entryDetailsPageCubit = EntryDetailsPageCubit(entryModel: widget.entryModel);

  bool _obscurePasswordBool = true;

  @override
  void initState() {
    super.initState();
    entryDetailsPageCubit.refresh();
  }

  @override
  void dispose() {
    scrollController.dispose();
    entryDetailsPageCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EntryDetailsPageCubit, EntryDetailsPageState>(
      bloc: entryDetailsPageCubit,
      builder: (BuildContext context, EntryDetailsPageState entryDetailsPageState) {
        return CustomScaffold(
          title: entryDetailsPageCubit.entryModel.name,
          body: BottomTooltipWrapper(
            blurBackgroundBool: false,
            tooltip: BottomTooltip(
              backgroundColor: AppColors.body2,
              actions: <Widget>[
                BottomTooltipItem(
                  assetIconData: AppIcons.menu_finish,
                  label: 'Export Entry',
                  onTap: () async {
                    await _selectEntry(widget.entryModel);
                  },
                ),
              ],
            ),
            child: GradientScrollbar(
              scrollController: scrollController,
              visibleBool: true,
              margin: const EdgeInsets.only(
                bottom: CustomBottomNavigationBar.contentHeight,
              ),
              child: CustomScrollView(
                controller: scrollController,
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: EntryForm(
                        websiteTextEditingController: entryDetailsPageCubit.websiteTextEditingController,
                        emailTextEditingController: entryDetailsPageCubit.emailTextEditingController,
                        usernameTextEditingController: entryDetailsPageCubit.usernameTextEditingController,
                        passwordTextEditingController: entryDetailsPageCubit.passwordTextEditingController,
                        readOnlyBool: true,
                        obscurePasswordBool: _obscurePasswordBool,
                        onTogglePasswordVisibility: () => setState(
                              () => _obscurePasswordBool = _obscurePasswordBool == false,
                        ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(
                      height: CustomBottomNavigationBar.contentHeight + 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectEntry(EntryModel entryModel) async {
    await NativeAutofillAuth.selectCredential(
      username: entryDetailsPageCubit.usernameTextEditingController.text,
      email: entryDetailsPageCubit.emailTextEditingController.text,
      password: entryDetailsPageCubit.passwordTextEditingController.text,
    );
  }
}
