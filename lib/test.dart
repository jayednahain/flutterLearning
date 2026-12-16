// typedef VideoObserver = void Function(String video);
//
// class YouTubeChannel{
//   // store the function
//   final List<VideoObserver> _observers = [];
//
//   void subscribe(VideoObserver observer){
//     _observers.add(observer);
//   }
//
//   void unSubscribe(VideoObserver observer){
//     _observers.remove(observer);
//   }
//
//   void uploadNewVideo(String title){
//     for (var obServer in _observers){
//       obServer(title);
//     }
//   }
// }
//
// void main(){
//   final channel = YouTubeChannel();
//   VideoObserver user1 = (video) => print('📱 User 1 নোটিফিকেশন পেল: $video');
//   VideoObserver user2 = (video) => print('💻 User 2 নোটিফিকেশন পেল: $video');
//
//   channel.subscribe(user1);
//   channel.subscribe(user2);
//   channel.uploadNewVideo('Flutter Observer Pattern with Typedef');
// }

// final names = ["Jayed", "Rahim", "Karim"];
// final people = names.map((name) {
//   return Person(name);
// }).toList();