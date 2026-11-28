import 'package:flutter_test/flutter_test.dart';
import 'package:myanime_1/services/auth_service.dart';
import 'package:myanime_1/services/favourites_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    AuthService.init(prefs);
    FavouritesService.init(prefs);
  });

  test('sign up, wrong password and duplicate username', () async {
    expect(await AuthService.signUp('sara', '123456'), isTrue);
    expect(await AuthService.signUp('sara', '654321'), isFalse);
    expect(await AuthService.logIn('sara', 'wrong1'), isFalse);
    expect(await AuthService.logIn('sara', '123456'), isTrue);
    expect(AuthService.currentUser, 'sara');
  });

  test('every user has their own favourites', () async {
    await AuthService.signUp('sara', '123456');
    await AuthService.signUp('mona', '123456');

    await AuthService.logIn('sara', '123456');
    await FavouritesService.toggle('1');

    await AuthService.logOut();
    await AuthService.logIn('mona', '123456');
    expect(FavouritesService.getIds(), isEmpty);
  });
}
