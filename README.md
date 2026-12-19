<p align="center">
  <a href="https://github.com/SurfacePHP/surface"><img src="docs/banner.svg" alt="SurfacePHP Calendar" width="100%"></a>
</p>

<p align="center"><strong>Open the system calendar with a new event ready for review.</strong></p>

<p align="center">
  <a href="https://packagist.org/packages/surfacephp/calendar"><img alt="Packagist downloads" src="https://img.shields.io/packagist/dt/surfacephp/calendar?style=flat-square&amp;logo=packagist"></a>
</p>

<p align="center">
  <a href="#installation">Installation</a> ·
  <a href="#usage">Usage</a> ·
  <a href="src/Calendar.php">PHP API</a> ·
  <a href="https://github.com/SurfacePHP/surface/blob/main/docs/plugins.md">Plugin guide</a> ·
  <a href="LICENSE">MIT</a> ·
  <a href="#sponsors">Sponsors</a>
</p>

## Installation

```sh
composer require surfacephp/calendar
```

Rebuild your Android app (API 33+).

On iOS 17+, the development backend uses the system event editor without
calendar read access. `show()` opens Calendar if the device supports its URL.

## Usage

Create a 30-minute event starting in an hour. Times are Unix seconds.

```php
use Surface\Calendar\Calendar;

$start = time() + 3600;
$event = Calendar::add('Design review', $start, $start + 1800);
```

<details>
<summary>API notes and limitations</summary>

System calendar event editor and date viewer. Times are Unix seconds. add opens a user-confirmed editor and returns true on handoff, not proof of saving. Requires a calendar app.

- `Calendar::add(string $title, int $start, int $end, string $location = '', string $description = '', bool $waitForResult = false)`
- `Calendar::show(int $timestamp)`

Pass `waitForResult: true` to `add` to wait for the editor to return.
`saved` means the editor returned `RESULT_OK`. `unconfirmed` covers
cancellation and calendar apps that do not report saves. `show` opens the date only.

</details>

## Sponsors

**Fully funded by [Layeron](https://layeron.dev).** · [Open Collective](https://opencollective.com/surfacephp) · [Become a sponsor](https://github.com/SurfacePHP/surface#sponsors)


## Desktop support

Linux, Windows and macOS: add opens a temporary UTF-8 iCalendar file in your default handler. Save is not confirmed. show opens the requested local day in Google Calendar, passing only the date. Temporary exports are retained for up to five minutes while the app runs; clean the OS temp folder after abnormal exits.
