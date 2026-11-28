# Repository Pattern + Riverpod — হাতে-কলমে শেখা (বাংলা গাইড)

> **লক্ষ্য:** `twg_client` প্রজেক্টে ডেটা কীভাবে চলে (Page → Provider → Repository → API) সেটা বোঝা।
> এজন্য একই স্ট্রাকচারে একটা ছোট অ্যাপ বানাব, ডেটা আসবে [jsonplaceholder](https://jsonplaceholder.typicode.com/) থেকে।

---

## সূচিপত্র

1. [Repository Pattern কী, আর কেন লোকে এটা ব্যবহার করে](#১-repository-pattern-কী-আর-কেন-লোকে-এটা-ব্যবহার-করে)
2. [পুরো ছবি — ডেটা কীভাবে চলে](#২-পুরো-ছবি--ডেটা-কীভাবে-চলে)
3. [যে ৪টা API ব্যবহার করব](#৩-যে-৪টা-api-ব্যবহার-করব)
4. [ফোল্ডার স্ট্রাকচার](#৪-ফোল্ডার-স্ট্রাকচার)
5. [ধাপে ধাপে বানানো (Step 1 – 13)](#৫-ধাপে-ধাপে-বানানো)
6. [চালিয়ে দেখুন — একটা ক্লিকে কী কী ঘটে](#৬-চালিয়ে-দেখুন--একটা-ক্লিকে-কী-কী-ঘটে)
7. [Riverpod চিট-শিট](#৭-riverpod-চিট-শিট)
8. [এবার twg_client পড়ুন](#৮-এবার-twg_client-পড়ুন)
9. [প্র্যাকটিস](#৯-প্র্যাকটিস)

---

## ১. Repository Pattern কী, আর কেন লোকে এটা ব্যবহার করে

### একটা রেস্টুরেন্টের উদাহরণ

| রেস্টুরেন্টে | অ্যাপে |
| --- | --- |
| আপনি (কাস্টমার) | **Page / UI** |
| ওয়েটার | **Provider** |
| কিচেন ম্যানেজার | **Repository** |
| বাজার / গুদাম | **API সার্ভার** (বা লোকাল ডেটাবেস) |

আপনি ওয়েটারকে বলেন "একটা বিরিয়ানি দিন"। চাল কোন দোকান থেকে এলো, কে রান্না করলো, এসব আপনি জানেন না, জানার দরকারও নেই।
কাল যদি রেস্টুরেন্ট দোকান বদলায়, আপনার অর্ডার দেওয়ার নিয়ম একই থাকে।

**Repository ঠিক এই কিচেন ম্যানেজার।** UI শুধু বলে "পোস্টগুলো দাও"। ডেটা API থেকে আসলো, ক্যাশ থেকে, নাকি ভুয়া ডেটা, UI সেটা জানে না।

### Repository ছাড়া কোড দেখতে কেমন ❌

```dart
// পেজের ভেতরেই সরাসরি API কল
class PostsPage extends StatefulWidget { ... }

class _PostsPageState extends State<PostsPage> {
  List<dynamic> posts = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dio = Dio();
    final res = await dio.get('https://jsonplaceholder.typicode.com/posts');
    setState(() => posts = res.data); // কাঁচা JSON সরাসরি UI-তে
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: posts.map((p) => Text(p['title'])).toList(), // 'title' বানান ভুল হলে? 😬
    );
  }
}
```

**সমস্যাগুলো:**

1. **একই কোড বারবার।** হোম পেজেও পোস্ট লাগলে আবার একই Dio কল লিখতে হবে।
2. **API বদলালে সব পেজ বদলাতে হবে।** URL বা JSON-এর key বদলালে ১০টা পেজ খুঁজে খুঁজে ঠিক করতে হবে।
3. **UI কাঁচা JSON নিয়ে কাজ করে।** `p['title']` এ বানান ভুল করলে compile হবে, কিন্তু রানটাইমে ক্র্যাশ।
4. **টেস্ট করা কঠিন।** ইন্টারনেট ছাড়া পেজটা টেস্ট করার কোনো উপায় নেই।
5. **এরর হ্যান্ডলিং এলোমেলো।** প্রতিটা পেজ নিজের মতো করে এরর ধরে।

### Repository দিয়ে কোড ✅

```dart
// Repository — API-এর সব ঝামেলা এখানে
class PostRepository {
  Future<List<Post>> getPosts() async {
    final response = await _apiClient.get('/posts');
    if (response.statusCode == 200) {
      return (response.data as List).map((e) => Post.fromJson(e)).toList();
    }
    throw ApiException('পোস্ট লোড করা যায়নি');
  }
}

// Page — শুধু দেখায়
final postsAsync = ref.watch(postsProvider);   // List<Post> আসবে, JSON না
Text(post.title)                                // টাইপ-সেফ, বানান ভুল হলে compile error
```

### সুবিধাগুলো এক নজরে

| সুবিধা | মানে কী |
| --- | --- |
| **এক জায়গায় সব API কোড** | `/posts` URL শুধু `PostRepository`-তে লেখা। বদলাতে হলে এক জায়গাতেই বদলান |
| **UI পরিষ্কার** | পেজ জানে না Dio, statusCode বা JSON কী। শুধু `Post` অবজেক্ট পায় |
| **টাইপ-সেফ** | `Post.fromJson` একবার লেখা, এরপর সব জায়গায় `post.title` |
| **ডেটার উৎস বদলানো সহজ** | কাল API-এর বদলে লোকাল DB লাগলে শুধু Repository বদলান, UI একই থাকে |
| **টেস্ট করা সহজ** | আসল Repository-র বদলে ভুয়া (Fake) Repository বসিয়ে ইন্টারনেট ছাড়াই টেস্ট |
| **টিমে কাজ ভাগ করা সহজ** | একজন UI বানায়, আরেকজন Repository। শুধু "চুক্তি"টা (interface) ঠিক থাকলেই হলো |

### `abstract class` (interface) কেন লাগে?

`twg_client`-এ দেখবেন `IBeachRepository` নামে একটা abstract class আছে। এটা একটা **চুক্তি**: "এই repository এই এই কাজগুলো পারবে।"

```dart
abstract class IPostRepository {
  Future<List<Post>> getPosts();
  Future<Post> getPostDetails(int id);
  Future<Post> createPost(CreatePostRequest request);
}
```

এখন এই চুক্তি মেনে দুই রকম repository বানানো যায়:

```dart
class PostRepository implements IPostRepository { ... }      // আসল — API কল করে
class FakePostRepository implements IPostRepository {          // ভুয়া — টেস্টের জন্য
  @override
  Future<List<Post>> getPosts() async => const [
        Post(id: 1, userId: 1, title: 'ভুয়া পোস্ট ১', body: 'ইন্টারনেট ছাড়াই!'),
      ];
  ...
}
```

Riverpod দিয়ে এক লাইনে আসলটার জায়গায় ভুয়াটা বসানো যায়, কোনো পেজ বদলাতে হয় না:

```dart
ProviderScope(
  overrides: [postRepositoryProvider.overrideWithValue(FakePostRepository())],
  child: const MyApp(),
)
```

> 💡 **মনে রাখুন:** Repository = "ডেটা কোথা থেকে আসবে, সেটা লুকিয়ে রাখার জায়গা।"

---

## ২. পুরো ছবি — ডেটা কীভাবে চলে

```text
┌──────────────────────────┐   ref.watch(postsProvider)   ┌──────────────────────────┐
│  Page (UI)               │ ───────────────────────────▶ │  Provider                │
│  ConsumerWidget          │                              │  FutureProvider /        │
│  .when(loading/error/    │ ◀─────── AsyncValue ──────── │  StateNotifierProvider   │
│        data)             │                              └────────────┬─────────────┘
└──────────────────────────┘                                           │ repository.getPosts()
                                                                       ▼
                                                          ┌──────────────────────────┐
                                                          │  Repository              │
                                                          │  statusCode চেক করে,     │
                                                          │  JSON → Model বানায়      │
                                                          └────────────┬─────────────┘
                                                                       │ _apiClient.get('/posts')
                                                                       ▼
                                                          ┌──────────────────────────┐
                                                          │  ApiClient (Dio)         │
                                                          │  baseUrl, timeout, log   │
                                                          └────────────┬─────────────┘
                                                                       ▼
                                                 https://jsonplaceholder.typicode.com/posts
```

**প্রতিটা লেয়ারের একটাই কাজ:**

| লেয়ার | কাজ | কী জানে না |
| --- | --- | --- |
| **Page** | দেখানো, ক্লিক নেওয়া | API, JSON, Dio |
| **Provider** | ডেটা ধরে রাখা, loading/error স্টেট সামলানো, UI-কে জানানো | URL, statusCode |
| **Repository** | API কল করা, statusCode চেক, JSON → Model | UI কেমন দেখতে |
| **Model** | JSON-এর আকৃতি Dart ক্লাসে | বাকি সব |
| **ApiClient** | HTTP কলের কমন সেটিং (baseUrl, header, token, log) | কোন ফিচার কল করছে |

### এই example ↔ twg_client মিল

| এই example | twg_client-এ | ফাইল (twg_client) |
| --- | --- | --- |
| `ApiClient` | `TwgApiClient` | `lib/core/network/twg_api_client.dart` |
| `apiClientProvider` (main-এ override) | `apiClientProvider` (main-এ override) | `lib/features/auth/presentation/providers/riverpod_providers.dart` |
| `ApiException` | `ApiException` | `lib/features/beach/data/repositories/beach_repository.dart` |
| `Post` model | `BeachResponse` | `lib/features/beach/data/models/beach_models.dart` |
| `IPostRepository` / `PostRepository` | `IBeachRepository` / `BeachRepository` | `lib/features/beach/data/repositories/beach_repository.dart` |
| `postRepositoryProvider` | `beachRepositoryProvider` | `lib/features/beach/presentation/providers/beach_providers.dart` |
| `postsProvider` (FutureProvider) | `featuredBeachesProvider` | ঐ একই ফাইল |
| `postDetailsProvider` (family) | `beachDetailsProvider` | ঐ একই ফাইল |
| `CreatePostNotifier` + `CreatePostState` | `AccountNotifier` + `AccountState` | `lib/features/account/presentation/providers/` |
| `Navigator.push` দিয়ে পেজ বদল | বেশিরভাগ স্ক্রিনে `Navigator.push` | — |

---

## ৩. যে ৪টা API ব্যবহার করব

| # | Method | URL | কী দেয় | কোথায় ব্যবহার |
| --- | --- | --- | --- | --- |
| 1 | `GET` | `/posts` | ১০০টা পোস্টের লিস্ট | পোস্ট লিস্ট পেজ |
| 2 | `GET` | `/posts/{id}` | একটা পোস্ট | পোস্ট ডিটেইল পেজ |
| 3 | `POST` | `/posts` | নতুন পোস্ট (status `201`, `id: 101`) | নতুন পোস্ট পেজ |
| 4 | `GET` | `/posts/{id}/comments` | একটা পোস্টের কমেন্ট | কমেন্ট পেজ |

> ⚠️ jsonplaceholder একটা ভুয়া সার্ভার। `POST` করলে `201` আর `id: 101` ফেরত দেয়, কিন্তু আসলে সেভ করে না। তাই লিস্টে নতুন পোস্টটা দেখাবে না, এটা স্বাভাবিক।

একটা পোস্টের JSON দেখতে এমন:

```json
{
  "userId": 1,
  "id": 1,
  "title": "sunt aut facere repellat...",
  "body": "quia et suscipit..."
}
```

---

## ৪. ফোল্ডার স্ট্রাকচার

```text
lib/
├── main.dart
├── core/                                  ← সব ফিচার যা শেয়ার করে
│   ├── error/
│   │   └── api_exception.dart
│   ├── network/
│   │   └── api_client.dart
│   └── providers/
│       └── core_providers.dart
└── features/
    ├── posts/
    │   ├── data/
    │   │   ├── models/
    │   │   │   └── post_model.dart
    │   │   └── repositories/
    │   │       └── post_repository.dart
    │   └── presentation/
    │       ├── providers/
    │       │   ├── post_providers.dart
    │       │   └── create_post_notifier.dart
    │       └── pages/
    │           ├── posts_listing_page.dart
    │           ├── post_details_page.dart
    │           └── create_post_page.dart
    └── comments/
        ├── data/
        │   ├── models/
        │   │   └── comment_model.dart
        │   └── repositories/
        │       └── comment_repository.dart
        └── presentation/
            ├── providers/
            │   └── comment_providers.dart
            └── pages/
                └── comments_page.dart
```

**নিয়ম:** প্রতিটা ফিচারে `data/` (model + repository) আর `presentation/` (providers + pages)।
twg_client-এ `domain/` ফোল্ডারও আছে, কিন্তু সেগুলো খালি, তাই আমরা বাদ দিয়েছি।

> **বানানোর ক্রম মনে রাখুন:** নিচ থেকে উপরে। **ApiClient → Model → Repository → Provider → Page**

---

## ৫. ধাপে ধাপে বানানো

### Step 1 — `dio` প্যাকেজ যোগ করুন

`twg_client` HTTP কলের জন্য `dio` ব্যবহার করে, তাই আমরাও তাই করব (`flutter_riverpod` আপনার প্রজেক্টে আগে থেকেই আছে)।

```bash
fvm flutter pub add dio
# fvm ব্যবহার না করলে: flutter pub add dio
```

> আপনার মেশিনে PATH-এর `flutter` হলো 3.0.0, কিন্তু প্রজেক্টের লাগবে Dart ^3.11.5। তাই `fvm flutter` (3.41.9) দিয়ে চালান।

---

### Step 2 — `ApiException` (core/error/api_exception.dart)

সব এরর একই রকম দেখানোর জন্য একটা নিজস্ব Exception।

```dart
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}
```

---

### Step 3 — `ApiClient` (core/network/api_client.dart)

পুরো অ্যাপে **একটাই** HTTP ক্লায়েন্ট। baseUrl, timeout, log সব এখানে একবার সেট করা।
(twg_client-এ এখানে token যোগ করার interceptor-ও আছে।)

```dart
import 'package:dio/dio.dart';

import '../error/api_exception.dart';

/// twg_client-এর TwgApiClient-এর ছোট ভার্সন।
/// সব HTTP কল এই একটা ক্লাস দিয়েই যাবে।
class ApiClient {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
        // TWG-র মতো: সব status code গ্রহণ করি, চেক করব repository-তে
        validateStatus: (status) => true,
      ),
    );

    // কনসোলে request/response দেখার জন্য (TWG-তে LoggingInterceptor)
    _dio.interceptors.add(LogInterceptor(responseBody: false));
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      // ইন্টারনেট নেই, timeout ইত্যাদি
      throw ApiException('নেটওয়ার্ক সমস্যা: ${e.message}');
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw ApiException('নেটওয়ার্ক সমস্যা: ${e.message}');
    }
  }
}
```

**`validateStatus: (status) => true` কেন?**
সাধারণত Dio 404/500 পেলে নিজেই exception ছোঁড়ে। এটা দিলে Dio কখনো status-এর জন্য exception ছোঁড়ে না, আমরা repository-তে নিজেরা `statusCode == 200` চেক করি। twg_client ঠিক এভাবেই করে।

---

### Step 4 — `apiClientProvider` (core/providers/core_providers.dart)

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

/// TWG-র riverpod_providers.dart-এর apiClientProvider-এর মতো।
/// এখানে শুধু "ফাঁকা জায়গা" রাখা হলো, আসল ApiClient দেওয়া হবে main.dart-এ।
final apiClientProvider = Provider<ApiClient>((ref) {
  throw UnimplementedError('apiClientProvider must be overridden in main.dart');
});
```

**এটা throw করে কেন?** twg_client-এ `TwgApiClient` বানাতে আগে `SharedPreferences` লাগে, যেটা `await` করে পেতে হয়। তাই `main()`-এ আগে ক্লায়েন্ট বানিয়ে তারপর `overrideWithValue` দিয়ে বসানো হয়। override করতে ভুলে গেলে এই এরর সাথে সাথে মনে করিয়ে দেবে।

---

### Step 5 — Post Model (features/posts/data/models/post_model.dart)

JSON ↔ Dart object। twg_client-এও সব `fromJson` এভাবে হাতে লেখা।

```dart
class Post {
  final int id;
  final int userId;
  final String title;
  final String body;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  /// JSON (Map) → Dart object
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }
}

/// নতুন পোস্ট বানানোর সময় সার্ভারে যা পাঠাব
class CreatePostRequest {
  final int userId;
  final String title;
  final String body;

  const CreatePostRequest({
    required this.userId,
    required this.title,
    required this.body,
  });

  /// Dart object → JSON (Map)
  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': title,
        'body': body,
      };
}
```

> `json['title'] as String? ?? ''` মানে: title না থাকলে (null) ফাঁকা স্ট্রিং বসাও, ক্র্যাশ কোরো না।

---

### Step 6 — Post Repository (features/posts/data/repositories/post_repository.dart)

**এটাই গাইডের মূল ফাইল।** API 1, 2, 3 এখানে।

```dart
import '/core/error/api_exception.dart';
import '/core/network/api_client.dart';
import '../models/post_model.dart';

/// "চুক্তি" — PostRepository কী কী কাজ পারবে।
/// TWG-তে: IBeachRepository
abstract class IPostRepository {
  Future<List<Post>> getPosts();
  Future<Post> getPostDetails(int id);
  Future<Post> createPost(CreatePostRequest request);
}

class PostRepository implements IPostRepository {
  final ApiClient _apiClient;

  PostRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // API 1: GET /posts
  @override
  Future<List<Post>> getPosts() async {
    final response = await _apiClient.get('/posts');

    if (response.statusCode == 200) {
      final list = response.data as List<dynamic>;
      return list
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw ApiException('পোস্ট লোড করা যায়নি', response.statusCode);
  }

  // API 2: GET /posts/{id}
  @override
  Future<Post> getPostDetails(int id) async {
    final response = await _apiClient.get('/posts/$id');

    if (response.statusCode == 200) {
      return Post.fromJson(response.data as Map<String, dynamic>);
    }
    throw ApiException('পোস্ট পাওয়া যায়নি', response.statusCode);
  }

  // API 3: POST /posts
  @override
  Future<Post> createPost(CreatePostRequest request) async {
    final response = await _apiClient.post('/posts', data: request.toJson());

    if (response.statusCode == 201) {
      return Post.fromJson(response.data as Map<String, dynamic>);
    }
    throw ApiException('পোস্ট তৈরি করা যায়নি', response.statusCode);
  }
}
```

**প্রতিটা মেথড একই ৩ ধাপ মানে:**

1. `_apiClient` দিয়ে কল করো
2. `statusCode` চেক করো
3. ঠিক থাকলে JSON → Model ফেরত দাও, না থাকলে `ApiException` ছোঁড়ো

> twg_client-এর যেকোনো repository খুললে এই একই ৩ ধাপ দেখবেন।

**`ApiClient` বাইরে থেকে কেন দেওয়া হচ্ছে (constructor-এ)?** Repository নিজে `ApiClient()` বানায় না, বাইরে থেকে নেয়। একে বলে **Dependency Injection**। এতে সব repository একই ক্লায়েন্ট শেয়ার করে, আর টেস্টে অন্য ক্লায়েন্ট দেওয়া যায়।

---

### Step 7 — Create Post Notifier (features/posts/presentation/providers/create_post_notifier.dart)

**ডেটা পড়া** (GET) হলে `FutureProvider` যথেষ্ট। কিন্তু **ডেটা লেখা** (POST) হলে loading, error, result নিজে সামলাতে হয়। তখন লাগে `StateNotifier`।

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/post_model.dart';
import '../../data/repositories/post_repository.dart';

/// স্ক্রিনের অবস্থা: লোড হচ্ছে? এরর? তৈরি হওয়া পোস্ট?
/// TWG: account_state.dart
class CreatePostState {
  final bool isLoading;
  final String? error;
  final Post? createdPost;

  const CreatePostState({
    this.isLoading = false,
    this.error,
    this.createdPost,
  });

  CreatePostState copyWith({
    bool? isLoading,
    String? error,
    Post? createdPost,
  }) {
    return CreatePostState(
      isLoading: isLoading ?? this.isLoading,
      error: error, // প্রতিবার না দিলে error মুছে যাবে
      createdPost: createdPost ?? this.createdPost,
    );
  }
}

/// TWG: account_notifier.dart
class CreatePostNotifier extends StateNotifier<CreatePostState> {
  final IPostRepository _repository;

  CreatePostNotifier(this._repository) : super(const CreatePostState());

  Future<bool> createPost({required String title, required String body}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final post = await _repository.createPost(
        CreatePostRequest(userId: 1, title: title, body: body),
      );
      state = state.copyWith(isLoading: false, createdPost: post);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}
```

**প্যাটার্নটা:**

```text
state = loading শুরু  →  repository কল  →  সফল? state = data  /  ব্যর্থ? state = error
```

`state = ...` লিখলেই যে পেজগুলো `ref.watch` করছে, সেগুলো রিবিল্ড হয়।
twg_client-এর `AccountNotifier.getProfile()` হুবহু এই প্যাটার্ন।

---

### Step 8 — Post Providers (features/posts/presentation/providers/post_providers.dart)

এখানে ৪ রকম provider, twg_client-এ এই ৪টাই বারবার দেখবেন।

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/core/providers/core_providers.dart';
import '../../data/models/post_model.dart';
import '../../data/repositories/post_repository.dart';
import 'create_post_notifier.dart';

// ─── ১. Repository Provider ───────────────────────────────────────
// TWG: beachRepositoryProvider
final postRepositoryProvider = Provider<IPostRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PostRepository(apiClient: apiClient);
});

// ─── ২. লিস্ট পড়া (FutureProvider) ───────────────────────────────
// TWG: featuredBeachesProvider
final postsProvider = FutureProvider<List<Post>>((ref) async {
  final repository = ref.watch(postRepositoryProvider);
  return repository.getPosts();
});

// ─── ৩. একটা আইটেম পড়া (FutureProvider.family) ──────────────────
// TWG: beachDetailsProvider
final postDetailsProvider = FutureProvider.family<Post, int>((ref, id) async {
  final repository = ref.watch(postRepositoryProvider);
  return repository.getPostDetails(id);
});

// ─── ৪. ডেটা লেখা / পাঠানো (StateNotifierProvider) ───────────────
// TWG: accountProvider, beachBookingProvider
final createPostProvider =
    StateNotifierProvider.autoDispose<CreatePostNotifier, CreatePostState>((ref) {
  final repository = ref.watch(postRepositoryProvider);
  return CreatePostNotifier(repository);
});
```

**provider-গুলো একটার সাথে আরেকটা চেইনের মতো জোড়া:**

```text
apiClientProvider  →  postRepositoryProvider  →  postsProvider / postDetailsProvider / createPostProvider
```

| Provider | কখন ব্যবহার |
| --- | --- |
| `Provider` | এমন কিছু যা বদলায় না (ApiClient, Repository) |
| `FutureProvider` | একবার async ডেটা আনা, প্যারামিটার ছাড়া |
| `FutureProvider.family` | async ডেটা, কিন্তু প্যারামিটার লাগে (যেমন `id`) |
| `StateNotifierProvider` | ইউজার কিছু করবে, স্টেট বদলাবে (ফর্ম, বুকিং, লগইন) |

> **`.autoDispose` কেন?** পেজ বন্ধ করলে স্টেট মুছে যায়, পরেরবার পেজ খুললে ফর্ম ফ্রেশ থাকে। twg_client বেশিরভাগ জায়গায় এটা ব্যবহার করে না, তাই সেখানে স্টেট পুরো অ্যাপ জুড়ে থেকে যায়।

---

### Step 9 — Posts Listing Page (features/posts/presentation/pages/posts_listing_page.dart)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/post_providers.dart';
import 'create_post_page.dart';
import 'post_details_page.dart';

class PostsListingPage extends ConsumerWidget {
  const PostsListingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // provider-কে "দেখছি" — ডেটা এলে UI নিজে থেকে রিবিল্ড হবে
    final postsAsync = ref.watch(postsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Posts')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreatePostPage()),
        ),
      ),
      body: postsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error.toString()),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(postsProvider), // আবার লোড
                child: const Text('আবার চেষ্টা করুন'),
              ),
            ],
          ),
        ),
        data: (posts) => RefreshIndicator(
          onRefresh: () => ref.refresh(postsProvider.future),
          child: ListView.separated(
            itemCount: posts.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final post = posts[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${post.id}')),
                title: Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PostDetailsPage(postId: post.id),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
```

**`.when()` এর ৩টা অবস্থা:** `loading` (ঘুরছে), `error` (repository থেকে `ApiException` এলে), `data` (`List<Post>` হাতে)।
খেয়াল করুন: এই পেজে কোথাও Dio, URL বা JSON নেই। 🎉

---

### Step 10 — Post Details Page (features/posts/presentation/pages/post_details_page.dart)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/features/comments/presentation/pages/comments_page.dart';
import '../providers/post_providers.dart';

class PostDetailsPage extends ConsumerWidget {
  final int postId;

  const PostDetailsPage({super.key, required this.postId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // family provider — কোন পোস্ট চাই সেটা আইডি দিয়ে বলছি
    final postAsync = ref.watch(postDetailsProvider(postId));

    return Scaffold(
      appBar: AppBar(title: Text('Post #$postId')),
      body: postAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(error.toString())),
        data: (post) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(post.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('User ID: ${post.userId}'),
              const SizedBox(height: 16),
              Text(post.body),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.comment),
                label: const Text('কমেন্ট দেখুন'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CommentsPage(postId: post.id),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

> একই `postId` দিয়ে দ্বিতীয়বার এই পেজ খুললে Riverpod ক্যাশ থেকে ডেটা দেয়, আবার API কল করে না।

---

### Step 11 — Create Post Page (features/posts/presentation/pages/create_post_page.dart)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/post_providers.dart';

class CreatePostPage extends ConsumerStatefulWidget {
  const CreatePostPage({super.key});

  @override
  ConsumerState<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends ConsumerState<CreatePostPage> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // ref.read — শুধু একবার কাজ করাতে (বাটন চাপলে), watch না
    final success = await ref.read(createPostProvider.notifier).createPost(
          title: _titleController.text.trim(),
          body: _bodyController.text.trim(),
        );

    if (!mounted) return;

    if (success) {
      final created = ref.read(createPostProvider).createdPost;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('পোস্ট তৈরি হয়েছে! id = ${created?.id}')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createPostProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('নতুন পোস্ট')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(labelText: 'Body'),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            if (state.error != null)
              Text(state.error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isLoading ? null : _submit,
                child: state.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Submit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**`ref.watch` বনাম `ref.read`:**

- `build()`-এর ভেতরে → **`ref.watch`** (স্টেট বদলালে রিবিল্ড চাই)
- বাটনের `onPressed`-এ → **`ref.read`** (শুধু একবার মেথড কল করব)

---

### Step 12 — Comments ফিচার (API 4)

নতুন ফিচার = একই রেসিপি আবার: **Model → Repository → Provider → Page**।

**features/comments/data/models/comment_model.dart**

```dart
class Comment {
  final int id;
  final int postId;
  final String name;
  final String email;
  final String body;

  const Comment({
    required this.id,
    required this.postId,
    required this.name,
    required this.email,
    required this.body,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as int,
      postId: json['postId'] as int,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );
  }
}
```

**features/comments/data/repositories/comment_repository.dart**

```dart
import '/core/error/api_exception.dart';
import '/core/network/api_client.dart';
import '../models/comment_model.dart';

abstract class ICommentRepository {
  Future<List<Comment>> getCommentsByPost(int postId);
}

class CommentRepository implements ICommentRepository {
  final ApiClient _apiClient;

  CommentRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  // API 4: GET /posts/{id}/comments
  @override
  Future<List<Comment>> getCommentsByPost(int postId) async {
    final response = await _apiClient.get('/posts/$postId/comments');

    if (response.statusCode == 200) {
      final list = response.data as List<dynamic>;
      return list
          .map((item) => Comment.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw ApiException('কমেন্ট লোড করা যায়নি', response.statusCode);
  }
}
```

**features/comments/presentation/providers/comment_providers.dart**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/core/providers/core_providers.dart';
import '../../data/models/comment_model.dart';
import '../../data/repositories/comment_repository.dart';

final commentRepositoryProvider = Provider<ICommentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return CommentRepository(apiClient: apiClient);
});

final commentsProvider =
    FutureProvider.family<List<Comment>, int>((ref, postId) async {
  final repository = ref.watch(commentRepositoryProvider);
  return repository.getCommentsByPost(postId);
});
```

**features/comments/presentation/pages/comments_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/comment_providers.dart';

class CommentsPage extends ConsumerWidget {
  final int postId;

  const CommentsPage({super.key, required this.postId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commentsAsync = ref.watch(commentsProvider(postId));

    return Scaffold(
      appBar: AppBar(title: Text('Comments (Post #$postId)')),
      body: commentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(error.toString())),
        data: (comments) => ListView.builder(
          itemCount: comments.length,
          itemBuilder: (context, index) {
            final comment = comments[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(comment.name),
                subtitle: Text('${comment.email}\n\n${comment.body}'),
                isThreeLine: true,
              ),
            );
          },
        ),
      ),
    );
  }
}
```

> খেয়াল করুন: `posts` ফিচারের ডিটেইল পেজ `comments` ফিচারের পেজ খোলে। twg_client-এও হোম পেজ অনেক ফিচারের provider ব্যবহার করে।

---

### Step 13 — `main.dart` (সব জোড়া লাগানো)

> ⚠️ আপনার এখনকার `main.dart` `HomeScreen` (counter/slider শেখার) খোলে। পুরনোটা রাখতে চাইলে আগে কপি করে রাখুন।

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/network/api_client.dart';
import 'core/providers/core_providers.dart';
import 'features/posts/presentation/pages/posts_listing_page.dart';

void main() {
  // ১. ApiClient একবারই তৈরি হচ্ছে
  final apiClient = ApiClient();

  runApp(
    ProviderScope(
      // ২. apiClientProvider-এর ফাঁকা জায়গায় আসল ApiClient বসিয়ে দিলাম
      overrides: [apiClientProvider.overrideWithValue(apiClient)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PostsListingPage(),
    );
  }
}
```

twg_client-এর `lib/main.dart`-এও `apiClientProvider.overrideWithValue(apiClient)` দেখবেন।

---

### Bonus — Fake Repository দিয়ে টেস্ট (ইন্টারনেট ছাড়া)

Repository pattern-এর সবচেয়ে বড় সুবিধা নিজের চোখে দেখুন। `test/fake_repo_test.dart` বানান:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_learning/features/posts/data/models/post_model.dart';
import 'package:flutter_learning/features/posts/data/repositories/post_repository.dart';
import 'package:flutter_learning/features/posts/presentation/providers/post_providers.dart';

class FakePostRepository implements IPostRepository {
  @override
  Future<List<Post>> getPosts() async => const [
        Post(id: 1, userId: 1, title: 'ভুয়া পোস্ট ১', body: 'ইন্টারনেট ছাড়াই!'),
        Post(id: 2, userId: 1, title: 'ভুয়া পোস্ট ২', body: 'টেস্টের জন্য'),
      ];

  @override
  Future<Post> getPostDetails(int id) async =>
      Post(id: id, userId: 1, title: 'ভুয়া', body: '...');

  @override
  Future<Post> createPost(CreatePostRequest request) async =>
      Post(id: 999, userId: request.userId, title: request.title, body: request.body);
}

void main() {
  test('fake repository দিয়ে postsProvider', () async {
    final container = ProviderContainer(
      overrides: [postRepositoryProvider.overrideWithValue(FakePostRepository())],
    );
    final posts = await container.read(postsProvider.future);
    expect(posts.length, 2);
    expect(posts.first.title, 'ভুয়া পোস্ট ১');
  });
}
```

```bash
fvm flutter test
```

`postsProvider` একটুও বদলায়নি, কিন্তু ডেটা এখন API থেকে না এসে Fake থেকে আসছে। এটা সম্ভব হলো কারণ provider-টা `IPostRepository` (চুক্তি) চায়, নির্দিষ্ট কোনো ক্লাস না।

> 💡 অ্যাপেও চেষ্টা করুন: `main.dart`-এর `overrides`-এ `postRepositoryProvider.overrideWithValue(FakePostRepository())` যোগ করে চালান। লিস্টে ভুয়া পোস্ট দেখাবে।

---

## ৬. চালিয়ে দেখুন — একটা ক্লিকে কী কী ঘটে

```bash
fvm flutter run
```

**ধরুন লিস্টে ৫ নম্বর পোস্টে ট্যাপ করলেন:**

```text
1. ListTile.onTap → Navigator.push(PostDetailsPage(postId: 5))
2. PostDetailsPage.build → ref.watch(postDetailsProvider(5))
3. postDetailsProvider → ref.watch(postRepositoryProvider) → repository.getPostDetails(5)
4. postRepositoryProvider → ref.watch(apiClientProvider) → main.dart-এ বসানো ApiClient
5. PostRepository.getPostDetails → _apiClient.get('/posts/5')
6. ApiClient → Dio → GET https://jsonplaceholder.typicode.com/posts/5
7. Response 200 → Post.fromJson(...) → Post অবজেক্ট
8. FutureProvider: loading → data(Post)
9. .when(data: ...) → স্ক্রিনে title আর body দেখায়
```

কনসোলে `LogInterceptor`-এর লগে `uri: https://jsonplaceholder.typicode.com/posts/5` আর `statusCode: 200` দেখবেন।

**এরর টেস্ট করুন:** ইন্টারনেট বন্ধ করে পুল-টু-রিফ্রেশ দিন → "নেটওয়ার্ক সমস্যা..." আর "আবার চেষ্টা করুন" বাটন দেখাবে।

---

## ৭. Riverpod চিট-শিট

| কোড | কী করে |
| --- | --- |
| `ref.watch(x)` | x দেখো, বদলালে রিবিল্ড করো। **build()-এ** |
| `ref.read(x)` | এখনকার মান একবার নাও। **বাটন/কলব্যাকে** |
| `ref.read(x.notifier).method()` | StateNotifier-এর মেথড কল করো |
| `ref.invalidate(x)` | ক্যাশ মুছে দাও, পরেরবার আবার লোড হবে |
| `ref.refresh(x.future)` | এখনই আবার লোড করো, Future ফেরত দেয় (RefreshIndicator-এর জন্য) |
| `asyncValue.when(loading:, error:, data:)` | FutureProvider-এর ৩টা অবস্থা আলাদা করে দেখানো |
| `xProvider(5)` | family provider-কে প্যারামিটার দেওয়া |
| `ConsumerWidget` | Stateless, কিন্তু `ref` পাওয়া যায় |
| `ConsumerStatefulWidget` | Stateful (controller লাগলে), `ref` পাওয়া যায় |
| `overrideWithValue(...)` | কোনো provider-এর মান বাইরে থেকে বসানো (main বা টেস্টে) |

---

## ৮. এবার twg_client পড়ুন

এই example বুঝে থাকলে twg_client-এর **beach** ফিচারটা এই ক্রমে খুলুন। প্রতিটা ফাইলে নিজেকে জিজ্ঞেস করুন: "আমার example-এ এর জোড়া কোনটা?"

| # | ফাইল (twg_client/lib/...) | কী খুঁজবেন |
| --- | --- | --- |
| 1 | `core/network/twg_api_client.dart` | `BASE_URL`, `validateStatus`, token যোগ করার interceptor |
| 2 | `main.dart` | `apiClientProvider.overrideWithValue(apiClient)` |
| 3 | `features/auth/presentation/providers/riverpod_providers.dart` | `apiClientProvider` এর `UnimplementedError` |
| 4 | `features/beach/data/models/beach_models.dart` | `BeachResponse.fromJson` |
| 5 | `features/beach/data/repositories/beach_repository.dart` | `IBeachRepository`, `getAllBeaches()`, statusCode চেক |
| 6 | `features/beach/presentation/providers/beach_providers.dart` | `beachRepositoryProvider`, `featuredBeachesProvider`, `beachDetailsProvider` (family), `beachBookingProvider` (StateNotifier) |
| 7 | `features/beach/presentation/pages/beaches_listing_page.dart` | `ref.watch(...)` আর `.when(...)` |
| 8 | `features/account/presentation/providers/account_notifier.dart` | `state = state.copyWith(loading...)` → repository → `state = ...` |

**twg_client-এ কিছু জিনিস example থেকে আলাদা:**

- `TwgApiClient` প্রতিটা request-এ `Bearer token` যোগ করে (secure storage থেকে)।
- কিছু provider ফাইলে UI-র জন্য আলাদা মডেলও আছে (যেমন `beach_providers.dart`-এ `BeachProperty`)।
- `domain/` ফোল্ডারগুলো খালি, তাই use-case লেয়ার নেই। Provider সরাসরি repository ডাকে, ঠিক আমাদের example-এর মতো।
- নেভিগেশন মিশ্র: auth পেজগুলো `go_router`, বাকি বেশিরভাগ `Navigator.push`।

---

## ৯. প্র্যাকটিস

নিজে করে দেখুন, প্রতিটায় একই রেসিপি: **Model → Repository → Provider → Page**।

1. **Users ফিচার:** `GET /users` দিয়ে `features/users/` বানান (নাম, ইমেইল, কোম্পানি দেখান)।
2. **পোস্ট ডিটেইলে লেখকের নাম:** `GET /users/{id}` দিয়ে `userDetailsProvider` (family) বানান, তারপর `PostDetailsPage`-এ `User ID: 1`-এর জায়গায় নাম দেখান।
3. **একটা ইউজারের পোস্ট:** `GET /posts?userId=1`। `ApiClient.get`-এর `queryParameters` ব্যবহার করুন।
4. **ডিলিট:** `ApiClient`-এ `delete()` মেথড যোগ করুন, `DELETE /posts/{id}` (status 200) দিয়ে repository-তে `deletePost` লিখুন।
5. **Fake দিয়ে চালান:** `main.dart`-এ `FakePostRepository` override করে অ্যাপ চালান, দেখুন UI একটুও না বদলে ডেটা বদলে গেছে।

> ✅ এগুলো পারলে twg_client-এ নতুন ফিচার যোগ করার জন্য আপনি প্রস্তুত। সেখানেও ঠিক এই ধাপগুলো মেনেই কাজ হয়।
