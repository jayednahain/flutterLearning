
import 'package:flutter_riverpod/flutter_riverpod.dart';


bool showPasswordSelector(AppState state) => state.showPassword;
double sliderPointSelector(AppState state) => state.slider;

final sliderProvider = StateProvider<AppState>((ref){
  return AppState(slider: .5, showPassword: true);
});


class AppState {
  final double slider;
  final bool showPassword;
  AppState({required this.slider, required this.showPassword});

  AppState copyWith({
    double? slider,
    bool? showPassword
  }) {
    return AppState(slider: slider ?? this.slider, showPassword: showPassword ?? this.showPassword);
  }

}