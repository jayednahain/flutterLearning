
import 'package:flutter_riverpod/flutter_riverpod.dart';

// working on single state
// final searchProvider = StateNotifierProvider<SearchNotifier,String>((ref){
//   return SearchNotifier();
// });
//
// class SearchNotifier extends StateNotifier<String>{
//   SearchNotifier():super('');
//
//   void search(String query){
//     state =query;
//   }
// }

bool isPasswordShowSelector(SearchState state) => state.isChange;
String searchTextSelector(SearchState state) => state.searchText;


final searchProvider = StateNotifierProvider<SearchNotifier,SearchState>((ref){
  return SearchNotifier();
});


class SearchNotifier extends StateNotifier<SearchState>{
  SearchNotifier():super(SearchState(searchText: "", isChange: false));

  void search(String query){
    state = state.copyWith(searchText: query);
  }

  void onChange(bool isChange){
    state = state.copyWith(isChange: isChange);
  }
}

class SearchState {
  final String searchText;
  final bool isChange;

  SearchState({required this.searchText,required  this.isChange});


  SearchState copyWith({
    String? searchText,
    bool? isChange
  }){
    return SearchState(
        searchText: searchText ?? this.searchText,
        isChange :isChange ?? this.isChange
    );
  }
}


