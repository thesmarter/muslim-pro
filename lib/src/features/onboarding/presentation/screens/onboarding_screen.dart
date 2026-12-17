import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension.dart';
import 'package:muslim/src/core/shared/dialogs/exit_app_dialog.dart';
import 'package:muslim/src/core/shared/widgets/empty.dart';
import 'package:muslim/src/core/shared/widgets/loading.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/home/presentation/screens/home_screen.dart';
import 'package:muslim/src/features/onboarding/presentation/controller/cubit/onboard_cubit.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  List<Empty> _getPages(BuildContext context) {
    return [
      Empty(
        title: S.of(context).onboardingUpdateTitle,
        isImage: false,
        isItemList: true,
        description: S.of(context).onboardingUpdateDesc,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pages = _getPages(context);
    // Root screen with nowhere to go back to: confirm before exiting.
    return ExitConfirmPopScope(
      child: BlocProvider(
        create: (context) => sl<OnboardCubit>()..start(),
        child: BlocConsumer<OnboardCubit, OnboardState>(
          listener: (context, state) {
            if (state is OnboardDoneState) {
              context.push(const HomeScreen());
            }
          },
          builder: (context, state) {
            if (state is! OnboardLoadedState) {
              return const Loading();
            }
            return Scaffold(
              appBar: AppBar(title: Text(appVersion()), centerTitle: true),
              body: PageView.builder(
                physics: const BouncingScrollPhysics(),
                controller: context.read<OnboardCubit>().pageController,
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  return pages[index];
                },
              ),
              bottomNavigationBar: BottomAppBar(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: SizedBox(
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          pages.length,
                          (index) => Dot(
                            index: index,
                            currentPageIndex: state.currentPageIndex,
                          ),
                        ),
                      ),
                      if (state.isFinalPage)
                        FilledButton(
                          child: Text(S.of(context).start),
                          onPressed: () {
                            context.read<OnboardCubit>().done();
                          },
                        )
                      else if (state.showSkipBtn)
                        TextButton(
                          child: Text(
                            S.of(context).skip,
                            style: const TextStyle(),
                          ),
                          onPressed: () {
                            context.read<OnboardCubit>().done();
                          },
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class Dot extends StatelessWidget {
  final int index;
  final int currentPageIndex;
  const Dot({super.key, required this.index, required this.currentPageIndex});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 10,
      width: currentPageIndex == index ? 25 : 10,
      margin: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
