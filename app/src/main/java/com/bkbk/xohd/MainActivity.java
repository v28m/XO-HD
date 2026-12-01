package com.bkbk.xohd;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.media.AudioManager;
import android.media.ToneGenerator;
import android.content.Intent;
import android.net.Uri;
import android.view.Gravity;
import android.view.View;
import android.widget.*;
import java.util.*;

public class MainActivity extends Activity {
    int navy=Color.rgb(10,16,35), panel=Color.rgb(24,35,63), cyan=Color.rgb(63,220,224), pink=Color.rgb(255,112,155), pale=Color.rgb(226,237,255);
    LinearLayout root, content, header;
    TextView status, score;
    Button[][] cells=new Button[3][3];
    int[] board=new int[9];
    int turn=1, mode=1, difficulty=1, language=0, sx=0, so=0, draws=0;
    boolean gameOver=false, soundOn=true;
    ToneGenerator tones;
    String[] levels={"Easy","Medium","Hard"};
    @Override public void onCreate(Bundle b){super.onCreate(b);getWindow().setStatusBarColor(navy);getWindow().setNavigationBarColor(navy);tones=new ToneGenerator(AudioManager.STREAM_MUSIC,65);showMenu();}
    GradientDrawable bg(int color,int radius){GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(radius);return d;}
    TextView label(String value,int size,int color,boolean bold){TextView t=new TextView(this);t.setText(value);t.setTextSize(size);t.setTextColor(color);t.setGravity(Gravity.CENTER);if(bold)t.setTypeface(Typeface.DEFAULT,Typeface.BOLD);return t;}
    Button button(String value,Runnable action){Button b=new Button(this);b.setText(value);b.setTextColor(Color.WHITE);b.setTextSize(16);b.setAllCaps(false);b.setBackground(bg(Color.rgb(38,61,94),24));b.setPadding(12,8,12,8);b.setOnClickListener(v->action.run());LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,54);lp.setMargins(0,7,0,7);content.addView(b,lp);return b;}
    void shell(String title){
        root=new LinearLayout(this);root.setOrientation(LinearLayout.VERTICAL);root.setGravity(Gravity.CENTER_HORIZONTAL);root.setPadding(22,16,22,12);root.setBackgroundColor(navy);
        ScrollView scroll=new ScrollView(this);scroll.setFillViewport(true);addContentView(scroll,new android.view.ViewGroup.LayoutParams(-1,-1));
        content=new LinearLayout(this);content.setOrientation(LinearLayout.VERTICAL);content.setGravity(Gravity.CENTER_HORIZONTAL);scroll.addView(content);
        TextView brand=label("✦  XO HD  ✦",32,Color.WHITE,true);content.addView(brand,new LinearLayout.LayoutParams(-1,65));
        TextView sub=label(title,14,Color.rgb(169,190,220),false);content.addView(sub,new LinearLayout.LayoutParams(-1,35));
    }
    String tr(String ar,String en){return language==0?ar:en;}
    void showMenu(){
        shell(tr("العب واستمتع بدون إنترنت","Play offline and have fun"));
        TextView lang=label(tr("اللغة / Language","Language / اللغة"),15,pale,true);content.addView(lang);
        button(language==0?"العربية  ✓":"English  ✓",()->{language=1-language;showMenu();});
        content.addView(label(tr("مستوى صعوبة الكمبيوتر","AI difficulty"),16,pale,true));
        String[] opts={tr("سهل","Easy"),tr("متوسط","Medium"),tr("صعب","Hard")};
        Spinner sp=new Spinner(this);ArrayAdapter<String> ad=new ArrayAdapter<>(this,android.R.layout.simple_spinner_dropdown_item,opts);sp.setAdapter(ad);sp.setSelection(difficulty);content.addView(sp,new LinearLayout.LayoutParams(-1,48));sp.setOnItemSelectedListener(new android.widget.AdapterView.OnItemSelectedListener(){public void onItemSelected(android.widget.AdapterView<?> a,View v,int p,long id){difficulty=p;}public void onNothingSelected(android.widget.AdapterView<?> a){}});
        content.addView(label(tr("طريقة اللعب","Game mode"),16,pale,true));
        button(tr("ضد الكمبيوتر (AI)","Vs Computer (AI)"),()->{mode=1;startGame();});
        button(tr("ضد شخص – لاعبان","2 Players – Same Device"),()->{mode=2;startGame();});
        button(tr("الصوت: تشغيل","Sound: ON"),()->{soundOn=!soundOn;showMenu();});
        TextView credit=label(tr("تطوير اللعبة: @BKBKKBK","Developed by: @BKBKKBK"),13,cyan,true);content.addView(credit,new LinearLayout.LayoutParams(-1,42));
        TextView rate=label(tr("اضغط هنا لتقييم اللعبة أو التواصل عبر تليجرام","Tap here to rate or contact on Telegram"),12,pale,false);content.addView(rate,new LinearLayout.LayoutParams(-1,42));rate.setOnClickListener(v->{try{startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("https://t.me/BKBKKBK")));}catch(Exception ignored){}});
        content.addView(label(tr("XO HD  •  إصدار 2.0","XO HD  •  Version 2.0"),11,Color.GRAY,false));
    }
    void startGame(){
        shell(tr("المباراة","Game"));
        TextView scores=label("",15,pale,true);content.addView(scores);updateScore(scores);
        status=label(tr("دور اللاعب X","Player X's turn"),19,Color.WHITE,true);content.addView(status,new LinearLayout.LayoutParams(-1,54));
        LinearLayout grid=new LinearLayout(this);grid.setOrientation(LinearLayout.VERTICAL);grid.setPadding(3,3,3,3);grid.setBackground(bg(panel,22));content.addView(grid,new LinearLayout.LayoutParams(-1,330));
        for(int r=0;r<3;r++){LinearLayout row=new LinearLayout(this);grid.addView(row,new LinearLayout.LayoutParams(-1,0,1));for(int c=0;c<3;c++){final int idx=r*3+c;Button cell=new Button(this);cells[r][c]=cell;cell.setText("");cell.setTextSize(36);cell.setTypeface(Typeface.DEFAULT,Typeface.BOLD);cell.setTextColor(cyan);cell.setBackground(bg(Color.rgb(31,45,76),14));LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,-1,1);lp.setMargins(3,3,3,3);row.addView(cell,lp);cell.setOnClickListener(v->move(idx));}}
        score=scores;
        button(tr("إعادة الجولة","Restart round"),()->reset());
        button(tr("القائمة الرئيسية","Main menu"),()->showMenu());
        button(tr("الصوت: ","Sound: ")+(soundOn?tr("تشغيل","ON"):tr("إيقاف","OFF")),()->{soundOn=!soundOn;beep(1);});
        TextView credit=label("Telegram: @BKBKKBK",13,cyan,true);content.addView(credit,new LinearLayout.LayoutParams(-1,40));credit.setOnClickListener(v->{startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse("https://t.me/BKBKKBK")));});
        reset();
    }
    void updateScore(TextView t){t.setText(tr("X: ","X: ")+sx+"     "+tr("تعادل: ","Draws: ")+draws+"     O: "+so);}
    void beep(int type){if(!soundOn||tones==null)return;try{tones.startTone(type==2?ToneGenerator.TONE_PROP_ACK:type==3?ToneGenerator.TONE_PROP_NACK:ToneGenerator.TONE_PROP_BEEP,120);}catch(Exception ignored){}}
    void move(int i){if(gameOver||board[i]!=0)return;board[i]=turn;refresh();beep(1);if(checkEnd())return;turn=3-turn;setStatus();if(mode==1&&turn==2){int ai=chooseAI();if(ai>=0){board[ai]=2;refresh();beep(2);if(checkEnd())return;}turn=1;setStatus();}}
    void setStatus(){status.setText(turn==1?tr("دور اللاعب X","Player X's turn"):(mode==1?tr("الكمبيوتر يفكر...","Computer's turn..."):tr("دور اللاعب O","Player O's turn")));}
    void refresh(){for(int i=0;i<9;i++){Button b=cells[i/3][i%3];b.setText(board[i]==1?"X":board[i]==2?"O":"");b.setTextColor(board[i]==1?cyan:pink);}}
    boolean checkEnd(){int w=winner();if(w!=0){gameOver=true;if(w==1)sx++;else so++;status.setText(w==1?tr("فاز اللاعب X!","Player X wins!"):mode==1?tr("فاز الكمبيوتر!","Computer wins!"):tr("فاز اللاعب O!","Player O wins!"));beep(2);updateScore(score);return true;}if(full()){gameOver=true;draws++;status.setText(tr("تعادل!","It's a draw!"));beep(3);updateScore(score);return true;}return false;}
    int winner(){int[][] l={{0,1,2},{3,4,5},{6,7,8},{0,3,6},{1,4,7},{2,5,8},{0,4,8},{2,4,6}};for(int[] a:l)if(board[a[0]]!=0&&board[a[0]]==board[a[1]]&&board[a[1]]==board[a[2]])return board[a[0]];return 0;}
    boolean full(){for(int v:board)if(v==0)return false;return true;}
    int chooseAI(){if(difficulty==0)return randomMove();int win=findMove(2);if(win>=0)return win;int block=findMove(1);if(block>=0)return block;if(difficulty==2){int best=minimaxRoot();if(best>=0)return best;}if(board[4]==0)return 4;return randomMove();}
    int randomMove(){ArrayList<Integer> a=new ArrayList<>();for(int i=0;i<9;i++)if(board[i]==0)a.add(i);return a.isEmpty()?-1:a.get(new Random().nextInt(a.size()));}
    int findMove(int player){for(int i=0;i<9;i++)if(board[i]==0){board[i]=player;boolean yes=winner()==player;board[i]=0;if(yes)return i;}return -1;}
    int minimax(boolean ai){int w=winner();if(w==2)return 10;if(w==1)return -10;if(full())return 0;int best=ai?-100:100;for(int i=0;i<9;i++)if(board[i]==0){board[i]=ai?2:1;int val=minimax(!ai);board[i]=0;best=ai?Math.max(best,val):Math.min(best,val);}return best;}
    int minimaxRoot(){int best=-100,idx=-1;for(int i=0;i<9;i++)if(board[i]==0){board[i]=2;int val=minimax(false);board[i]=0;if(val>best){best=val;idx=i;}}return idx;}
    void reset(){Arrays.fill(board,0);turn=1;gameOver=false;refresh();setStatus();}
    @Override protected void onDestroy(){super.onDestroy();if(tones!=null)tones.release();}
}
