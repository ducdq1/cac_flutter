# cac_flutter — Null-safety / Flutter 3.44 Migration

Tài liệu này ghi lại tiến độ và cách làm migration null-safety + Flutter 3.44 / Dart 3.12
cho project `citizen_app` (thư mục `cac_flutter`).

> ✅ **HOÀN TẤT 2026-07-20: `flutter analyze` = "No issues found!"** (0 errors, 0 warnings, 0 infos — từ 2407 lỗi ban đầu). Toàn bộ project sạch hoàn toàn.
>
> **Đợt dọn warning (sau khi hết errors):**
> - `dart fix --apply` xử lý toàn bộ unused/duplicate/unnecessary import, dead null-aware, v.v.
> - Deprecation đã migrate: `SvgPicture color:`→`colorFilter: ColorFilter.mode(...,BlendMode.srcIn)`; `launch/canLaunch`→`launchUrl/canLaunchUrl(Uri.parse())`; `VideoPlayerController.network`→`.networkUrl(Uri.parse())`; `WillPopScope`→`PopScope(canPop:, onPopInvokedWithResult:)`; `Radio groupValue/onChanged`→`RadioGroup<T>`; `ui.window`→`PlatformDispatcher.instance`; `textScaleFactor`→`textScaler: TextScaler.linear()`; `Matrix4..scale()`→`..scaleByDouble()`.
> - **Bug ẩn được sửa luôn**: 3 bloc chưa migrate (`bottom_navigation_bloc`, `chat_bloc`, `notification_bloc`) vẫn dùng `mapEventToState` (chết ở bloc 9 — event không được xử lý) → chuyển sang `on<Event>`+`emit`. Các login-guard bị vô hiệu (`userName == null` luôn false) → sửa thành `userName.isEmpty`/`isEmpty || == 'null'`.
> - Model/entity extends Equatable có field mutable → `// ignore: must_be_immutable`. Field write-only (gán trong initState, không đọc) → `// ignore: unused_field`. Method private không dùng → xóa.
>
> ⚠️ `flutter analyze` sạch KHÔNG đảm bảo 100% runtime — cần chạy thử app trên thiết bị (nhất là các API đổi hành vi: PopScope, RadioGroup, notifications, permission, mobile_scanner) và verify lại các login-guard vừa kích hoạt.
>
> Cập nhật lần cuối: 2026-07-20

## 0. Cách đo tiến độ

```bash
flutter analyze 2>&1 | grep -c "error •"        # tổng số lỗi
flutter analyze lib/features/<feature> 2>&1 | grep -c "error •"   # theo feature
```

Bắt đầu: **2407 lỗi**. Hiện tại: **~1300 lỗi**.

## 1. Trạng thái theo feature

| Feature | Trạng thái | Lỗi còn lại |
|---|---|---|
| `authentication` | ✅ Xong | 0 |
| `common` | ✅ Xong | 0 |
| `address_picker` | ✅ Xong | 0 |
| `paht/domain/entities` | ✅ Xong | 0 |
| `paht/data/models` | ✅ Xong | 0 |
| `paht/domain/usecases` | ✅ Xong | 0 |
| `paht/data/data_sources` | ✅ Xong | 0 |
| `paht/data/repositories` | ✅ Xong | 0 |
| `paht/presentation/bloc` | ✅ Xong (6 bloc đã chuyển on\<Event\>) | 0 |
| `paht/presentation/pages` | ⏳ | ~331 |
| `paht/presentation/widgets` | ⏳ đang làm (đã xong: paht_item, ckbg_item, ckbg_detail, quotation_detail, report_widget, product_item, paht_list) | ~137 |
| `profile` | ⬜ Chưa | ~251 |
| `home` | ⬜ Chưa | ~131 |
| `chat` | ⬜ Chưa | ~78 |
| `customer` | ⬜ Chưa | ~81 |
| `lib/main.dart`, `simple_bloc_observer.dart` | ⬜ Chưa | ~4 |

> Tổng hiện tại: **~1017 lỗi** (bắt đầu 2407).

**Thứ tự đề xuất:** hoàn tất `paht` (chỉ còn pages/widgets) → `home` → `customer` → `profile` → `chat` → `main.dart`.
Lý do: các feature UI đều phụ thuộc `common` + model layer (đã xong).

**Lưu ý quan trọng — PahtEntity vs PahtModel:** usecase/repository trả về `List<PahtEntity>`/`List<CKBGEntity>`/`List<StatusEntity>`, nhưng state giữ `List<PahtModel>` v.v. Trong bloc đã xử lý bằng `(await usecase(...)).cast<PahtModel>()`. Ở pages/widgets nếu gặp lỗi kiểu tương tự thì cast tương tự, HOẶC cân nhắc đổi type state sang Entity (chưa làm vì sợ lan sang pages).
Ngoài ra có **3 định nghĩa `SearchProductParam` trùng tên** (choose_product_page, paht_detail_page, ckbg_choose_product_page) — bản có `limit/offset/type` nằm ở `paht_detail_page.dart` (đã nullable hóa).

## 2. Các mẫu sửa lỗi (patterns)

### 2.1 Null-safety cơ bản
- Named param optional / field chưa init → thêm `?`:
  - `String phone;` → `String? phone;`
  - `SignInEvent({this.phone})` với field `String? phone`
- Field được gán trong `initState()` → dùng `late`:
  - `AnimationController controller;` → `late AnimationController controller;`
- Map JSON có giá trị nullable: `jsonEncode(<String, String?>{...})`
- Gọi hàm/field nullable: `widget.onSubmit?.call(...)`, `state.entity?.name`, `x ?? ''`

### 2.2 http (package:http)
`client.post('url', ...)` giờ cần `Uri`:
```dart
client.post(Uri.parse('$baseUrl/...'), headers: {...}, body: body)
```
`http.get(url)` → `http.get(Uri.parse(url))`.

### 2.3 Bloc 9 — bỏ mapEventToState
API cũ `Stream<State> mapEventToState(event) async* { ... yield X; }` đã bị xóa.
Chuyển sang:
```dart
MyBloc() : super(InitState()) {
  on<MyEvent>(_onEvent);
}
Future<void> _onEvent(MyEvent event, Emitter<MyState> emit) async {
  ...
  emit(SomeState());
}
```
`super(null)` → phải có state khởi tạo thật (thêm class `XxxInitState`).
Trong `catch (e)`: `e.message` → `(e as dynamic).message?.toString()`.

**6 bloc trong `paht` vẫn dùng API cũ, cần chuyển:**
create_issue, create_ckbg, personal_paht, public_paht, detailed_paht, status_paht.

### 2.4 Widget bị xóa
- `RaisedButton(color: c, shape: s, child: ...)` → `ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: c, shape: s), child: ...)`
- `OutlineButton(borderSide: b, shape: s)` → `OutlinedButton(style: OutlinedButton.styleFrom(side: b, shape: s))`
- `FlatButton` → `TextButton`
- `BottomNavigationBarItem(title: Text(x))` → `label: x`
- callback `(String value)` cho validator/onFieldSubmitted của TextFormField giờ là nullable: `(String? value)`

### 2.4b flutter_slidable v3 (API mới hoàn toàn)
API cũ `Slidable.builder(actionPane: SlidableDrawerActionPane(), secondaryActionDelegate: SlideActionBuilderDelegate(... IconSlideAction(iconWidget:, onTap:) ...))` đã bị xóa. Mẫu mới:
```dart
Slidable(
  endActionPane: ActionPane(
    motion: const DrawerMotion(),
    extentRatio: 0.5,
    children: [
      CustomSlidableAction(   // dùng CustomSlidableAction cho icon SVG tùy biến
        backgroundColor: <color>,
        onPressed: (_) => onEdit?.call(),
        child: SvgPicture.asset(...),
      ),
      ...
    ],
  ),
  child: _itemWidget(context),
)
```
Đã sửa 4 file item widget: paht_item, ckbg_item, ckbg_detail_item, quotation_detail_item.

### 2.4c Mẫu item-widget (rất hay lặp lại ở paht widgets)
- Field model `final XModel? model` → nếu luôn được truyền thì đổi `required this.model` (non-null) để bỏ hàng loạt lỗi "receiver can be null". Sau đó chỉ còn lỗi ở các FIELD nullable của model.
- `model.field == null ? '' : model.field` → `model.field ?? ''`
- `model.strField.isNotEmpty` → `(model.strField ?? '').isNotEmpty`; `.toUpperCase()` tương tự.
- `model.intField` truyền vào hàm nhận `int` → `model.intField ?? 0`.
- `handleTime(model.dateStr)` (đã guard `!= null`) → `model.dateStr!`.

### 2.5 Widget key
`final Key key;` field + `this.key` param → bỏ field, đổi thành:
```dart
MyWidget({Key? key, ...}) : super(key: key);
```

## 3. Package đã thay / gỡ

| Package cũ (đã gỡ) | Thay bằng |
|---|---|
| `route_transitions` | Shim nội bộ: `lib/core/routes/route_transitions.dart` (`PageRouteTransition` + enum `AnimationType`) |
| `platform_device_id` | `device_info_plus` (xem `captcha_widget.dart`: Android `androidInfo.id`, iOS `iosInfo.identifierForVendor`) |
| `flutter_absolute_path` | ✅ Chỉ là import chết (API không được gọi) — đã xóa import ở `paht_remote_data_source.dart` và `cus_remote_data_source.dart`. |

## 4. Quyết định lớn: bỏ 3 widget vendored

Trước đây project copy 3 file của Flutter (đổi tên) chỉ để thêm 1 tính năng `isMandate`
(dấu `*` đỏ cho field bắt buộc): `input_decorator_custom.dart` (~4278 dòng),
`text_field_custom.dart` (~1103 dòng), `text_form_field_custom.dart` (~374 dòng).

**Đã chọn: THAY bằng widget built-in của Flutter** (user duyệt).
- Đã xóa `input_decorator_custom.dart` và `text_field_custom.dart`.
- `TextFormFieldCustom` giờ là wrapper mỏng quanh `TextFormField` của Flutter.
- `CInputDecoration` mới ở `lib/features/common/widgets/inputs/c_input_decoration.dart`
  — map sang `InputDecoration`, giữ `isMandate` (khi true + có labelText thì render label kèm ` *` đỏ).

## 5. Script nullify hàng loạt (cho model/entity/bloc/state/event)

Với các file chỉ toàn khai báo field + constructor (models, entities, bloc event/state),
dùng script Python để thêm `?` tự động (nhanh hơn sửa tay), rồi `flutter analyze` sửa nốt phần còn lại.

Ý tưởng script (đã dùng cho `paht/data/models`, `paht/domain/entities`, `paht/presentation/bloc`, `paht/domain/usecases`):
- Field đơn `  Type name;` (kể cả `final`, kể cả `int/bool/double`) → `Type? name;`
- Param constructor kiểu `Type name` trước `,`/`}` (1 dòng hoặc nhiều dòng) → `Type? name`
- `List<Object> get props` → `List<Object?> get props`
- BỎ QUA: dòng có `=` (đã có default), có `=>`, có `required`, method có `()`

⚠️ Lưu ý: script có thể làm nullable một model được feature khác dùng (vd `CategoryModel`
dùng bởi `cus_group_widget` trong auth) → sau khi chạy phải `flutter analyze` TOÀN BỘ,
không chỉ feature đang làm, để bắt regression.

## 6. Việc còn lại của `paht` (chi tiết)

1. **`data_sources/paht_remote_data_source.dart`**: thay `flutter_absolute_path`; `Uri.parse` cho các http call; `http.post/put/get` cần `body`/named args đúng; vài chỗ nullable (`isNotEmpty`, for-in trên nullable) → `!`/`?`; hàm `Future<bool>` thiếu return.
2. **`data/repositories/paht_repository_impl.dart`**: 1 param `id` nullable, 1 hàm `Future<bool>` thiếu return.
3. **6 bloc**: chuyển `mapEventToState` → `on<Event>` (mục 2.3).
4. **pages/widgets (~590 lỗi)**: chủ yếu là consumer của state/model nullable → thêm `?`/`!`/`?? default`; RaisedButton/OutlineButton; `late` cho controller/focusNode.

## 7. Ghi chú môi trường
- Flutter 3.44.6, Dart 3.12.2, sdk `>=3.4.0 <4.0.0`.
- pubspec đã cập nhật (bloc ^9, get_it ^8, intl ^0.20.2, device_info_plus ^11.1.0, v.v.).
