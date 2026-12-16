
import 'package:flutter_riverpod/flutter_riverpod.dart';


bool showPasswordSelector(AppState state) => state.showPassword;
double sliderPointSelector(AppState state) => state.slider;

// final sliderProvider = StateProvider<AppState>((ref){
//   return AppState(slider: .5, showPassword: true);
// });
//

class AppState {
  final double slider;
  final bool showPassword;
  AppState({required this.slider, required this.showPassword});

  AppState copyWith({
    double? slider,
    bool? showPassword
  }) {
    return AppState(
        slider: slider ?? this.slider,
        showPassword: showPassword ?? this.showPassword);
  }

}

// slider_provider.dart
class AppStateNotifier extends Notifier<AppState> {
  @override
  AppState build() => AppState(slider: .5, showPassword: true);

  // use this for common use
  void updateState({double? slider, bool? showPassword}) {
    state = state.copyWith(slider: slider, showPassword: showPassword);
  }

  void setSlider(double value) {
    state = state.copyWith(slider: value);
  }

  void toggleShowPassword() {
    state = state.copyWith(showPassword: !state.showPassword);
  }
}

final sliderProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);