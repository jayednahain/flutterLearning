```dart

typedef VideoObserver = void Function(String video);

// ১. SUBJECT (যার কাছে খবর আছে)
class YouTubeChannel {
  final List<void Function(String video)> _observers = []; // সাবস্ক্রাইবার লিস্ট

  void subscribe(VideoObserver observer) {
    _observers.add(observer); // অবজার্ভার যুক্ত হলো
  }

  void unsubscribe(VideoObserver observer) {
    _observers.remove(observer); // অবজার্ভার চলে গেল
  }

  void uploadNewVideo(String title) {
    // নতুন কিছু ঘটলেই সব অবজার্ভারকে জানিয়ে দেওয়া!
    for (var observer in _observers) {
      observer(title);
    }
  }
}

void main() {
  final channel = YouTubeChannel();

  // ২. OBSERVER (যারা নজর রাখছে)
  // void user1(String video) => print('📱 User 1 নোটিফিকেশন পেল: $video');
  //  void user2(String video) => print('💻 User 2 নোটিফিকেশন পেল: $video');
  VideoObserver user1 = (video) => print('📱 User 1 নোটিফিকেশন পেল:$video');
  VideoObserver user2 = (video) => print('💻 User 2 নোটিফিকেশন পেল: $video');

  channel.subscribe(user1);
  channel.subscribe(user2);

  // চ্যানেলে নতুন ভিডিও এলো -> অটোমেটিক দুজনই খবর পেয়ে গেল!
  channel.uploadNewVideo('Flutter Observer Pattern Bangla');
}
```