# surfacephp/calendar

System calendar event editor and date viewer. Times are Unix seconds. add opens a user-confirmed editor and returns true on handoff, not proof of saving. Requires a calendar app.

Android 13+ · MIT. Install from a private Composer repository and rebuild the app.
Each call returns a `Surface\NativeRequest`; handle errors and cancellation.

```php
use Surface\Calendar\Calendar;
```

- `Calendar::add(string $title, int $start, int $end, string $location = '', string $description = '', bool $waitForResult = false)`
- `Calendar::show(int $timestamp)`

Pass `waitForResult: true` to `add` to wait for the editor to return.
`saved` means the editor returned `RESULT_OK`. `unconfirmed` covers
cancellation and calendar apps that do not report saves. `show` opens the date only.
