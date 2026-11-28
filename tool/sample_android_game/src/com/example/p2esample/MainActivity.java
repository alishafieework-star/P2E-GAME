package com.example.p2esample;

import android.app.Activity;
import android.os.Bundle;
import android.widget.LinearLayout;
import android.widget.TextView;

public final class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        LinearLayout column = new LinearLayout(this);
        column.setOrientation(LinearLayout.VERTICAL);
        column.setPadding(48, 48, 48, 48);
        TextView title = new TextView(this);
        title.setText("P2E Sample Game");
        title.setTextSize(28);
        TextView body = new TextView(this);
        body.setText("Version 2. The update replaced version 1.");
        body.setTextSize(16);
        column.addView(title);
        column.addView(body);
        setContentView(column);
    }
}
