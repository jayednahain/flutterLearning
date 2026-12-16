import 'package:flutter/material.dart';
import 'package:flutter_learning/providers/counter_provider.dart';
import 'package:flutter_learning/providers/custom_provider.dart';
import 'package:flutter_learning/providers/switch_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/slider_provider.dart';
import '../providers/user_providers.dart';

TextStyle CustomTextStyle (){
  return TextStyle(fontSize: 60);
}

class HomeScreen extends ConsumerWidget {
  HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text("Multiprovider")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Consumer(builder: (context, ref, child){
            print("icon : re-build run ---"); // ← here, top of builder
            // final isShowPassword = ref.watch(sliderProvider.notifier).state.showPassword;
            // final isShowPassword = ref.watch(sliderProvider).showPassword
            final isShowPassword = ref.watch(sliderProvider.select(showPasswordSelector));

            return InkWell(
              onTap: (){
                // final stateProvider = ref.read(sliderProvider.notifier);
                // stateProvider.state = stateProvider.state.copyWith(showPassword: !isShowPassword);

                //use with the common function
                // ref.read(sliderProvider.notifier).updateState(showPassword: !isShowPassword);

                // use with the separate function
                ref.read(sliderProvider.notifier).toggleShowPassword();
              },
              child: Container(
                height: 150,
                width: 150,
                child: isShowPassword ? Icon(Icons.play_arrow, size: 100,) : Icon(Icons.pause_circle, size: 100,),
              ),
            );
          }),

          Consumer(builder: (context, ref, child){
            // final sliderValue = ref.watch(sliderProvider);
            final slider = ref.watch(sliderProvider.select(sliderPointSelector));

            return Container(
              width: 200,
              height: 200,
              color: Colors.red.withValues(alpha: slider),
            );
          }),
          Consumer(builder: (context, ref, child){
            print("slider : re-build run ---");
            final sliderValue = ref.watch(sliderProvider.select(sliderPointSelector));
            return Slider( value: sliderValue, onChanged: (value){
              // final stateProvider = ref.read(sliderProvider.notifier);
              // stateProvider.state = stateProvider.state.copyWith(slider: value);

              //use with the common function
              // ref.read(sliderProvider.notifier).updateState(slider: value);

              // use with the separate function
              ref.read(sliderProvider.notifier).setSlider(value);
            });
          })
        ],
      ),
    );
  }
}




