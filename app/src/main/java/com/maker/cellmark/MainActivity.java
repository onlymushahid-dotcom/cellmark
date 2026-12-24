package com.maker.cellmark;
import android.app.Activity;
import android.content.*;
import android.net.Uri;
import android.os.*;
import android.provider.MediaStore;
import android.util.Base64;
import android.webkit.*;
import android.widget.Toast;
import java.io.OutputStream;

public class MainActivity extends Activity {
  private ValueCallback<Uri[]> pick;
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    WebView w = new WebView(this);
    w.getSettings().setJavaScriptEnabled(true);
    w.getSettings().setDomStorageEnabled(true);
    w.addJavascriptInterface(this, "Android");
    w.setWebChromeClient(new WebChromeClient() {
      @Override public boolean onShowFileChooser(WebView v, ValueCallback<Uri[]> cb, FileChooserParams p) {
        if (pick != null) pick.onReceiveValue(null);
        pick = cb;
        Intent i = new Intent(Intent.ACTION_GET_CONTENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*").putExtra(Intent.EXTRA_ALLOW_MULTIPLE, p.getMode() == FileChooserParams.MODE_OPEN_MULTIPLE);
        startActivityForResult(i, 1);
        return true;
      }
    });
    setContentView(w);
    w.loadUrl("file:///android_asset/index.html");
  }
  @Override protected void onActivityResult(int req, int res, Intent data) {
    if (req != 1 || pick == null) return;
    Uri[] out = WebChromeClient.FileChooserParams.parseResult(res, data);
    if (res == RESULT_OK && data != null && data.getClipData() != null) {
      ClipData c = data.getClipData();
      out = new Uri[c.getItemCount()];
      for (int k = 0; k < out.length; k++) out[k] = c.getItemAt(k).getUri();
    }
    pick.onReceiveValue(out);
    pick = null;
  }
  @JavascriptInterface public void full(boolean on) {
    runOnUiThread(() -> getWindow().getDecorView().setSystemUiVisibility(on
        ? android.view.View.SYSTEM_UI_FLAG_FULLSCREEN | android.view.View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | android.view.View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
        : 0));
  }
  @JavascriptInterface public void save(String name, String base64) {
    String msg = "Saved in Downloads: " + name;
    try {
      ContentValues v = new ContentValues();
      v.put(MediaStore.Downloads.DISPLAY_NAME, name);
      Uri u = getContentResolver().insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, v);
      try (OutputStream o = getContentResolver().openOutputStream(u)) { o.write(Base64.decode(base64, Base64.DEFAULT)); }
    } catch (Exception e) { msg = "Save failed: " + e.getMessage(); }
    final String m = msg;
    runOnUiThread(() -> Toast.makeText(this, m, Toast.LENGTH_LONG).show());
  }
}
