[![CI](https://github.com/tiffanyekklesia/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/tiffanyekklesia/myportofolio_mobile/actions/workflows/main.yaml)

# MyPortfolio Mobile

A Flutter portfolio app with education and project forms, public project
listing, Django REST Framework integration, and token-based authentication.

## Setup and run

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

The [Django backend repository](https://github.com/tiffanyekklesia/myportofolio)
provides public `GET /api/v1/educations/` and token-authenticated
`POST /api/v1/educations/` endpoints, along with token login/logout. Its
deployment URL was not supplied, so end-to-end testing against a deployed
server is pending. Set `API_BASE_URL` to the backend root URL (without a
trailing slash); the Android emulator default is `http://10.0.2.2:8000`.

To run the backend locally from its repository:

```powershell
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

The default API URL is `http://10.0.2.2:8000`, which is reachable from an
Android emulator. For a physical Android device, run:

```powershell
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

Flutter Web requires the Django backend to allow the local web origin through
CORS.

## Validation

```powershell
dart format .
flutter analyze
flutter test --no-test-assets
```

Generated `*.g.dart` files are ignored by Git and regenerated locally and in CI.
To run on Android, install Android Studio and the Android SDK, then complete
the setup steps reported by `flutter doctor`.

## Tutorial 10 status and backend prerequisite

The Flutter client implements public project and education lists/details,
token login/logout, and guarded project and education creation. The linked
Django repository now contains the Education model and serializer, public
Education listing, token-authenticated creation, token obtain/logout
endpoints, and CORS support for local Flutter Web development. Apply its
migrations before starting the API. `SessionAuthentication` remains enabled
for existing browser workflows.

Set the repository Actions variable `API_BASE_URL` to the deployed Django API
root URL (without a trailing slash) to build the APK against deployment. It is
not a secret. Do not store passwords or private tokens in Actions variables.

## AI disclosure

GitHub Copilot in VS Code assisted with interpreting the supplied Tutorial 10
PDF and assignment checklist, implementing the Flutter API client, typed
models, authentication flow, project and education list/detail/form flows,
CI workflow, tests, and documentation. Prompts provided the required behavior
and requested implementation in the existing repository patterns without
committing or pushing. I reviewed the changes against the API/model fields and
existing application structure. The separate Django backend was extended and
tested locally, but no deployed API URL was provided, so live end-to-end
verification remains outstanding. AI-generated code can miss runtime,
network, CORS, or environment-specific issues, so CI and deployment checks
remain necessary.

### AI prompting history

- Asked Copilot to read all of Tutorial 10 and apply its requirements without
  committing.
- After identifying the Assignment 6 Django repository, requested its
  Education API and token-auth support alongside the mobile integration. The
  deployed API URL remains unavailable.
- Earlier prompts covered Assignment 8 navigation, forms, validation,
  documentation, and tests.

### Assignment 8

1. `Navigator.push()` adds a route on top of the current screen, `Navigator.pushReplacement()` replaces the current route, and `Navigator.pop()` removes the current route and returns to the previous one. The Add Education action card uses `Navigator.push()` to open the form while preserving Home underneath. The Home drawer option closes the drawer with `Navigator.pop()` and then uses `Navigator.pushReplacement()` to show Home instead of the form.
2. The `Scaffold` provides the app shell, the `AppBar` keeps the same top bar styling across pages, and the `Drawer` gives a consistent navigation menu on every screen. The same primary color is used for the AppBar and Drawer header on the home screen and education form, so the portfolio theme remains visually consistent.
3. This layout was chosen so the form stays readable and usable on smaller screens. The `SingleChildScrollView` allows the form to scroll when the keyboard is open or when there is limited vertical space, while the padding and spacing keep the fields separated and easy to tap and read.
4. `GlobalKey<FormState>` gives access to the form state, `validator` checks each field before submission, and `validate()` runs the validators when Save is pressed. For example, an empty institution value is rejected because it is required, and a value containing only spaces is not accepted. Simply choosing a `TextFormField` or a keyboard type is not enough because validation logic is still needed to enforce business rules and required data.

### Assignment 9

1. `@JsonSerializable(fieldRename: FieldRename.snake)` keeps Dart properties
   idiomatic (`fieldOfStudy`) while mapping them to the DRF serializer key
   (`field_of_study`). `@JsonKey(includeToJson: false)` prevents the
   server-assigned `id` from being sent in a create request. Using a typed
   `Education` model avoids a likely key mismatch or accidentally posting an
   `id` when constructing raw maps in a widget.
2. Creating the `Future` in `initState()` means rebuilding the list after
   unrelated UI changes does not issue duplicate GET requests. `ApiException`
   preserves the HTTP status and message so the UI can distinguish errors and
   offer retry; returning `null` would make an API failure indistinguishable
   from a successful empty response.
3. Django `SessionAuthentication` identifies browser requests using a session
   cookie and uses CSRF protection for unsafe methods. DRF `TokenAuthentication`
   authenticates mobile requests with an explicit `Authorization: Token ...`
   header, which works without a browser session cookie. The mobile app uses
   token authentication, while keeping session authentication enabled on
   Django preserves session-based access such as the browsable API and other
   browser workflows.
4. The `build` job delegates to `very_good_workflows` for dependency
   installation, the configured `build_runner` setup, formatting, static
   analysis, and tests with coverage (generated files excluded; minimum
   coverage is set to zero). The dependent `build_apk` job installs
   dependencies, generates models, builds a release APK, and uploads it as
   `app-release-apk`. `*.g.dart` files are derived from annotated models, so
   Git ignores them to avoid committing generated output; CI runs code
   generation before analysis, tests, and APK compilation.
