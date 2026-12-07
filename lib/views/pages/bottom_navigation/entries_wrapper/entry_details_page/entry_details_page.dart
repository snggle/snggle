import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/bottom_navigation/entries_wrapper/entry_details_page/entry_details_page_cubit.dart';
import 'package:snggle/bloc/pages/bottom_navigation/entries_wrapper/entry_details_page/entry_details_page_state.dart';
import 'package:snggle/config/app_icons/app_icons.dart';
import 'package:snggle/shared/models/entries/entry_model.dart';
import 'package:snggle/shared/router/router.gr.dart';
import 'package:snggle/views/pages/entry_create_edit/entry_page_type.dart';
import 'package:snggle/views/widgets/custom/custom_bottom_navigation_bar/custom_bottom_navigation_bar.dart';
import 'package:snggle/views/widgets/custom/custom_scaffold.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog_option.dart';
import 'package:snggle/views/widgets/form/entry_form/entry_form.dart';
import 'package:snggle/views/widgets/form/entry_form/entry_form_totp_code_field.dart';
import 'package:snggle/views/widgets/generic/gradient_scrollbar.dart';
import 'package:snggle/views/widgets/icons/asset_icon.dart';

@RoutePage()
class EntryDetailsPage extends StatefulWidget {
  final EntryModel entryModel;
  final bool newEntryBool;
  final Future<void>? creationRouteCompletedFuture;
  final VoidCallback? openingAnimationCompletedVoidCallback;

  const EntryDetailsPage({
    required this.entryModel,
    this.newEntryBool = false,
    this.creationRouteCompletedFuture,
    this.openingAnimationCompletedVoidCallback,
    super.key,
  });

  @override
  State<StatefulWidget> createState() => _EntryDetailsPageState();
}

class _EntryDetailsPageState extends State<EntryDetailsPage> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController _displayedTotpCodeTextEditingController = TextEditingController();

  late final EntryDetailsPageCubit entryDetailsPageCubit = EntryDetailsPageCubit(entryModel: widget.entryModel);

  bool _obscurePasswordBool = true;

  @override
  void initState() {
    super.initState();
    entryDetailsPageCubit.totpCodeTextEditingController.addListener(_updateDisplayedTotpCode);
    entryDetailsPageCubit.refresh();

    if (widget.newEntryBool) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_handleEntryCreated());
        }
      });
    }
  }

  @override
  void dispose() {
    entryDetailsPageCubit.totpCodeTextEditingController.removeListener(_updateDisplayedTotpCode);
    _displayedTotpCodeTextEditingController.dispose();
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
          actions: <Widget>[
            InkWell(
              onTap: _openEditEntryPage,
              child: const Padding(
                padding: EdgeInsets.only(right: 6),
                child: AssetIcon(AppIcons.menu_rename),
              ),
            ),
          ],
          body: GradientScrollbar(
            scrollController: scrollController,
            visibleBool: true,
            margin: const EdgeInsets.only(bottom: CustomBottomNavigationBar.contentHeight),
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
                      onTogglePasswordVisibility: () => setState(() => _obscurePasswordBool = _obscurePasswordBool == false),
                      totpSectionWidget: entryDetailsPageState.totpExistsBool
                          ? EntryFormTotpCodeField(
                              remainingSeconds: entryDetailsPageState.totpRemainingSeconds,
                              totpTimerValueListenable: entryDetailsPageCubit.totpTimerValueListenable,
                              totpTextEditingController: _displayedTotpCodeTextEditingController,
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleEntryCreated() async {
    bool animationCompletedBool = await _hasOpeningAnimationCompleted();
    bool openingInterruptedBool = mounted == false || animationCompletedBool == false;
    if (openingInterruptedBool) {
      return;
    }

    widget.openingAnimationCompletedVoidCallback?.call();

    await widget.creationRouteCompletedFuture;

    bool pageUnmountedBool = mounted == false;
    if (pageUnmountedBool) {
      return;
    }

    _showSuccessDialog(
      'The entry creation process has been completed.',
    );
  }

  Future<bool> _hasOpeningAnimationCompleted() async {
    ModalRoute<dynamic>? route = ModalRoute.of(context);
    Animation<double>? animation = route?.animation;

    bool animationCompletedBool = route == null || animation == null || animation.status == AnimationStatus.completed;
    if (animationCompletedBool) {
      return true;
    }

    Completer<bool> animationCompleter = Completer<bool>();

    void animationStatusListener(AnimationStatus status) {
      bool animationJustCompletedBool = status == AnimationStatus.completed && animationCompleter.isCompleted == false;
      if (animationJustCompletedBool) {
        animationCompleter.complete(true);
      }
    }

    animation.addStatusListener(animationStatusListener);

    try {
      return await Future.any<bool>(<Future<bool>>[
        animationCompleter.future,
        route.popped.then((_) => false),
      ]);
    } finally {
      animation.removeStatusListener(animationStatusListener);
    }
  }

  Future<void> _openEditEntryPage() async {
    bool modificationSavedBool =
        (await AutoRouter.of(context).push<bool>(
          EntryCreateEditRoute(
            entryPageType: EntryPageType.edit,
            entryModel: entryDetailsPageCubit.entryModel,
            obscurePasswordBool: _obscurePasswordBool,
            parentFilesystemPath: entryDetailsPageCubit.entryModel.filesystemPath,
          ),
        )) ??
        false;

    setState(() => _obscurePasswordBool = true);

    if (modificationSavedBool == false || mounted == false) {
      return;
    }

    unawaited(entryDetailsPageCubit.refresh());
    _showSuccessDialog('The entry modification process has been completed.');
  }

  void _showSuccessDialog(String message) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) => CustomDialog(
        title: 'Success',
        content: Text(message, textAlign: TextAlign.center),
        options: <CustomDialogOption>[
          CustomDialogOption(
            label: 'Done',
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  void _updateDisplayedTotpCode() {
    String totpCode = entryDetailsPageCubit.totpCodeTextEditingController.text;
    String displayedTotpCode = '${totpCode.substring(0, 3)} ${totpCode.substring(3)}';

    setState(() {
      _displayedTotpCodeTextEditingController.text = displayedTotpCode;
    });
  }
}
