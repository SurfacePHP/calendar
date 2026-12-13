package dev.surfacephp.plugins.calendar;

import android.app.Activity;
import dev.surfacephp.app.SurfacePlugin;
import java.util.function.Consumer;
import org.json.JSONException;
import org.json.JSONObject;
import android.content.Intent;
import android.provider.CalendarContract;
import android.provider.CalendarContract.Events;
import android.content.ContentUris;

public final class Calendar implements SurfacePlugin {
    private static final int ADD = 0x5c35;
    private Consumer<JSONObject> editor;

    @Override
    public void onActivityResult(int code, int result, Intent data) {
        if (code != ADD || editor == null) return;
        Consumer<JSONObject> callback = editor;
        editor = null;
        reply(callback, result == Activity.RESULT_OK ? "saved" : "unconfirmed", null);
    }

    private static void reply(Consumer<JSONObject> done, Object value, String error) {
        try {
            JSONObject response = new JSONObject().put("ok", error == null);
            if (error != null) response.put("error", error);
            else response.put("value", value == null ? JSONObject.NULL : value);
            done.accept(response);
        } catch (JSONException invalid) {
            throw new IllegalStateException(invalid);
        }
    }

    @Override
    public void call(Activity a, String op, JSONObject p, Consumer<JSONObject> done) {
        try {
            Intent intent;
            if ("add".equals(op)) {
                long start = p.getLong("start"), end = p.getLong("end");
                if (end <= start) throw new IllegalArgumentException("Invalid event interval");
                intent = new Intent(Intent.ACTION_INSERT, Events.CONTENT_URI)
                    .putExtra(Events.TITLE, p.getString("title"))
                    .putExtra(Events.EVENT_LOCATION, p.optString("location"))
                    .putExtra(Events.DESCRIPTION, p.optString("description"))
                    .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, Math.multiplyExact(start, 1000L))
                    .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, Math.multiplyExact(end, 1000L));
            } else if ("show".equals(op)) {
                intent = new Intent(Intent.ACTION_VIEW, ContentUris.withAppendedId(
                    CalendarContract.CONTENT_URI.buildUpon().appendPath("time").build(),
                    Math.multiplyExact(p.getLong("timestamp"), 1000L)));
            } else throw new IllegalArgumentException("Unknown operation");
            if ("add".equals(op) && p.optBoolean("waitForResult")) {
                if (editor != null) throw new IllegalStateException("Event editor already open");
                a.startActivityForResult(intent, ADD);
                editor = done;
            } else {
                a.startActivity(intent);
                reply(done, true, null);
            }
        } catch (Exception error) {
            reply(done, null, error.toString());
        }
    }

}
