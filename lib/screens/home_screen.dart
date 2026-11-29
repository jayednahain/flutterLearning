import 'package:flutter/material.dart';
import 'package:flutter_learning/providers/counter_provider.dart';
import 'package:flutter_learning/providers/custom_provider.dart';
import 'package:flutter_learning/providers/switch_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/user_providers.dart';

TextStyle CustomTextStyle (){
  return TextStyle(fontSize: 60);
}

final counter = MyStateProvider<int>(() => 0);

class TestProvider extends ConsumerStatefulWidget {
  const TestProvider({super.key});

  @override
  ConsumerState<TestProvider> createState() => _TestProviderState();
}

class _TestProviderState extends ConsumerState<TestProvider> {
  // callback টা field-এ রাখো, যাতে পরে remove করা যায়
  late final OnUpdate<int> _onUpdate = (_) {
    if (mounted) setState(() {});
  };

  @override
  void initState() {
    super.initState();
    counter.watch(_onUpdate);
  }

  @override
  void dispose() {
    counter.unwatch(_onUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Count: ${counter.state}'),
        ElevatedButton(
          onPressed: () => counter.state++,
          child: const Text('+'),
        ),
      ],
    );
  }
}



class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("my provider app")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Consumer(
                builder: (context , ref, child){
                  final count = ref.watch(counterProvider);

                  print("Buuld -2");
                  return Text(count.toString(), style: CustomTextStyle());
                }
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(onPressed: (){
                  ref.read(counterProvider.notifier).state++;
                }, child: Text("+", style:CustomTextStyle() )),
                ElevatedButton(onPressed: (){
                  ref.read(counterProvider.notifier).state--;
                }, child: Text("-", style:CustomTextStyle() ))
              ],
            ),
            Consumer(builder:(context, ref, child){
              final currentStatus =  ref.watch(switchProvider);
              print("switch build : -----");
              return Switch(value: currentStatus, onChanged: (value){
                ref.read(switchProvider.notifier).state= value;
              });
            }),

            TestProvider()


          ],
        ),
      ),
    );;
  }
}


// class HomeScreen extends ConsumerWidget {
//   const HomeScreen({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     print("----1");
//     return Scaffold(
//       appBar: AppBar(title: const Text("my provider app")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Consumer(
//                 builder: (context , ref, child){
//                   final count = ref.watch(counterProvider);
//
//                   print("Buuld -2");
//                   return Text(count.toString(), style: CustomTextStyle());
//                 }
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 ElevatedButton(onPressed: (){
//                   ref.read(counterProvider.notifier).state++;
//                 }, child: Text("+", style:CustomTextStyle() )),
//                 ElevatedButton(onPressed: (){
//                   ref.read(counterProvider.notifier).state--;
//                 }, child: Text("-", style:CustomTextStyle() ))
//               ],
//             ),
//             Consumer(builder:(context, ref, child){
//               final currentStatus =  ref.watch(switchProvider);
//               print("switch build : -----");
//               return Switch(value: currentStatus, onChanged: (value){
//                 ref.read(switchProvider.notifier).state= value;
//               });
//             })
//
//
//           ],
//         ),
//       ),
//     );
//   }
// }


// class HomePage extends ConsumerStatefulWidget {
//   const HomePage({super.key});
//
//   @override
//   ConsumerState<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends ConsumerState<HomePage> {
//
//   @override
//   Widget build(BuildContext context) {
//     // final name = ref.watch(nameProvider);
//     // final age = ref.watch(ageProvider);
//     final counter = ref.watch(counterProvider);
//     return Scaffold(
//       appBar: AppBar(title: const Text("my provider app")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Consumer(
//                 builder: (context , ref, child){
//                   return Text(counter.toString(), style: CustomTextStyle());
//                 },
//                 child: Text(counter.toString(), style: CustomTextStyle())
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 ElevatedButton(onPressed: (){
//
//                 }, child: Text("+", style:CustomTextStyle() )),
//                 ElevatedButton(onPressed: (){
//
//                 }, child: Text("-", style:CustomTextStyle() ))
//               ],
//             )
//             // Text(name, style: CustomTextStyle()),
//             // Text(age.toString(), style: CustomTextStyle()),
//
//           ],
//         ),
//       ),
//     );
//   }
// }


// class HomePage extends ConsumerWidget {
//   const HomePage({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     var nameSubscribe = ref.watch(name);
//     var ageSubscribe = ref.watch(age);
//     return Scaffold(
//       appBar: AppBar(
//           title:Text("my provider app")
//       ),
//       body: Center(child: Column(
//         // crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children:[
//             Text(nameSubscribe),
//             Text(ageSubscribe.toString())
//           ])),
//
//     );
//
//   }
// }





