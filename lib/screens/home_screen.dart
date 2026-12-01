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
    print("FFFFFF----1\n");
    return Scaffold(
      appBar: AppBar(title: Text("Multiprovider")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Consumer(builder: (context, ref, child){
            print("FF------3333");
            final sliderValue = ref.watch(sliderProvider);
            return Container(
              width: 200,
              height: 200,
              color: Colors.red.withValues(alpha: sliderValue.slider),
            );
          }),
          Consumer(builder: (context, ref, child){
            final sliderValue = ref.watch(sliderProvider);
            print("FF+++");
            return Slider( value: sliderValue.slider, onChanged: (value){
              /*ref.watch(sliderProvider.notifier).state = value;*/
            });
          })
        ],
      ),
    );
  }
}




