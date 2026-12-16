import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_learning/providers/search_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeSearchScreen extends ConsumerWidget {
  const HomeSearchScreen({super.key});

  @override
  Widget build(BuildContext context , WidgetRef ref) {


    return Scaffold(
      appBar: AppBar(title: Text("Search provider")),
      body: Column(
        children: [
          Consumer(builder: (context, ref, child){
            final searchProviderState = ref.watch(searchProvider);
            return TextField(
              obscureText: searchProviderState.isChange,
              onChanged: (value){
                print("---1-BUild : TextField ");
                ref.read(searchProvider.notifier).search(value);
                print("value: " + value);
              },
            );
          }
          )
          ,
          Consumer(builder: (context, ref, child){
           final searchText = ref.watch(searchProvider.select(searchTextSelector));
           print("---2-BUild : Text ");

           return  Text(searchText);
         }),
          Consumer(builder:(context, ref, child){
            final isShowPassword = ref.watch(searchProvider.select(isPasswordShowSelector));
            print("---3-BUild : Switch ");

            return  Switch(value: isShowPassword, onChanged: (value){
              ref.read(searchProvider.notifier).onChange(value);
            });
          })
        ],
      ),

    );
  }
}
