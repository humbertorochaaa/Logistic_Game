using System;
using System.IO;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using static System.Math;

// Oficina de sprites. Cada unidade de piso mede 2 x 1 pixels na projeção.
partial class Art {
    struct P {
        public int x,y;
        public P(double x,double y) {this.x=(int)Round(x); this.y=(int)Round(y);}
        public static P operator +(P a,P b)=>new P(a.x+b.x,a.y+b.y);
        public static P operator -(P a,P b)=>new P(a.x-b.x,a.y-b.y);
    }
    const int ink=0x172c40, dark=0x203b50, iron=0x38556b, steel=0x688497, lite=0xbcd0cf, white=0xfff4d8, sun=0xffc141, red=0xe25835, teal=0x168588;
    static int W,H,ox,oy;
    static int[] im;
    static Random rng=new Random(155);
    static int R(int n)=>rng.Next(n);
    static int pick(params int[] a)=>a[R(a.Length)];
    static void Begin(int w,int h,int x=0,int y=0){W=w;H=h;ox=x;oy=y;im=new int[w*h];}
    static Bitmap BitmapOf(){
        var b=new Bitmap(W,H,PixelFormat.Format32bppArgb);
        var d=b.LockBits(new Rectangle(0,0,W,H),ImageLockMode.WriteOnly,b.PixelFormat);
        Marshal.Copy(im,0,d.Scan0,im.Length);
        b.UnlockBits(d);return b;
    }
    static void Save(string file){if(curva!=null){Captura(file);return;}using(var b=BitmapOf()) b.Save("art/"+file+".png",ImageFormat.Png);}
    static void Blit(int[] a,int w,int x,int y){
        for(int i=0;i<a.Length;i++) if(a[i]!=0)im[x+i%w+(y+i/w)*W]=a[i];
    }
    static int mix(int a,int b,double t){
        return (int)(((a>>16)&255)*(1-t)+((b>>16)&255)*t)*65536+(int)(((a>>8)&255)*(1-t)+((b>>8)&255)*t)*256+(int)((a&255)*(1-t)+(b&255)*t);
    }
    static int shade(int c,double t=.25)=>mix(c,0x112441,t);
    static int hi(int c,double t=.25)=>mix(c,0xfff7cd,t);
    static void dot(int x,int y,int c){if(x>=0&&x<W&&y>=0&&y<H)im[x+y*W]=c|unchecked((int)0xff000000);}
    static void rect(int x,int y,int w,int h,int c){
        int r=Min(W,x+w),end=Min(H,y+h);
        for(int j=Max(0,y);j<end;j++)for(int i=Max(0,x);i<r;i++) im[i+j*W]=c|unchecked((int)0xff000000);
    }
    static void ellipse(int x,int y,int w,int h,int c){
        for(int j=-h;j<=h;j++){int a=(int)Round(w*Sqrt(1-j*j/(double)Max(1,h*h)));rect(x-a,y+j,2*a+1,1,c);}
    }
    static void line(int x,int y,int a,int b,int c,int weight=1){
        int dx=a-x,dy=b-y,n=Max(1,Max(Abs(dx),Abs(dy)));
        for(int i=0;i<=n;i++)rect(x+(int)Round(i*dx/(double)n)-weight/2,y+(int)Round(i*dy/(double)n)-weight/2,weight,weight,c);
    }
    static void L(P a,P b,int c,int w=1)=>line(a.x,a.y,b.x,b.y,c,w);
    static void poly(int c,params P[] v){
        int l=H,r=0;
        foreach(P a in v){l=Min(l,a.y);r=Max(r,a.y);}
        for(int y=Max(0,l); y<Min(H,r);y++){
            double lo=1e6,hi=-1e6;
            for(int i=0;i<v.Length;i++){
                P a=v[i],b=v[(i+1)%v.Length];
                if((a.y<=y)==(b.y<=y)) continue;
                double x=a.x+(y-a.y)*(b.x-a.x)/(double)(b.y-a.y);
                lo=Min(lo,x); hi=Max(hi,x);
            }
            if(hi>=lo)rect((int)Round(lo),y,(int)Round(hi)-(int)Round(lo)+1,1,c);
        }
        for(int i=0;i<v.Length;i++)L(v[i],v[(i+1)%v.Length],c);
    }
    static P I(double x,double y,double z=0)=>curva==null?new P(ox+2*(x-y),oy+x+y-z):
        new P(ox+2*((gc+gs)*x+(gs-gc)*y),oy+(gc-gs)*x+(gc+gs)*y-z);
    static void wire(double x,double y,double z,double u,double v,double h,int c,int w=1)=>L(I(x,y,z),I(u,v,h),c,w);
    static void T(double x,double y,double w,double d,double z,int c)=>poly(c,I(x,y,z),I(x+w,y,z),I(x+w,y+d,z),I(x,y+d,z));
    static void F(double x,double y,double z,double w,double h,int c)=>poly(c,I(x,y,z),I(x+w,y,z),I(x+w,y,z+h),I(x,y,z+h));
    static void S(double x,double y,double z,double d,double h,int c)=>poly(c,I(x,y,z),I(x,y+d,z),I(x,y+d,z+h),I(x,y,z+h));
    static void B(double x,double y,double w,double d,double z,double h,int top,int f=-1,int s=-1,int border=0){
        if(f<0)f=shade(top,.19);if(s<0)s=shade(top,.41);
        double a=x+w,b=y+d,u=z+h;
        F(x,b,z,w,h,f);S(a,y,z,d,h,s);T(x,y,w,d,u,top);
        if(border>0){
            P[] e={I(x,y,u),I(a,y,u),I(a,y,z),I(a,b,z),I(x,b,z),I(x,b,u)};
            for(int i=0;i<6;i++)L(e[i],e[(i+1)%6],border);
            wire(a,b,u,a,b,z,shade(s));wire(a,y,u,a,b,u,shade(s,.15));wire(x,b,u,a,b,u,hi(f,.25));
        }
    }
    static void sh(double x,double y,double w,double d,double z=0,int c=0x8799a6){
        T(x-1,y,w+5,d+2,z,c);T(x,y,w+2,d+1,z,shade(c,.16));
    }
    static readonly Dictionary<char,string> glyph=new Dictionary<char,string>{
        ['A']="7/5/7/5/5",['B']="6/5/6/5/6",['C']="7/4/4/4/7",['D']="6/5/5/5/6",['E']="7/4/6/4/7",['F']="7/4/6/4/4",['G']="7/4/5/5/7",['H']="5/5/7/5/5",['I']="7/2/2/2/7",['J']="1/1/1/5/7",['K']="5/5/6/5/5",['L']="4/4/4/4/7",['M']="5/7/7/5/5",['N']="5/7/7/7/5",['O']="7/5/5/5/7",['P']="7/5/7/4/4",['Q']="7/5/5/7/1",['R']="7/5/6/5/5",['S']="7/4/7/1/7",['T']="7/2/2/2/2",['U']="5/5/5/5/7",['V']="5/5/5/5/2",['W']="5/5/7/7/5",['X']="5/5/2/5/5",['Y']="5/5/2/2/2",['Z']="7/1/2/4/7",
        ['0']="7/5/5/5/7",['1']="2/6/2/2/7",['2']="7/1/7/4/7",['3']="7/1/7/1/7",['4']="5/5/7/1/1",['5']="7/4/7/1/7",['6']="7/4/7/5/7",['7']="7/1/1/1/1",['8']="7/5/7/5/7",['9']="7/5/7/1/7",['-']="0/0/7/0/0"
    };
    static void Label(string t,P p,int size,int c,int tilt=1){
        for(int i=0;i<t.Length;i++)if(glyph.ContainsKey(t[i])){
            string[] rows=glyph[t[i]].Split('/');
            for(int j=0;j<5;j++)for(int k=0;k<3;k++)if(((rows[j][0]-48)&(4>>k))!=0)
                for(int u=0;u<size;u++){
                    int offset=(4*i+k)*size+u;
                    rect(p.x+offset,p.y+j*size+tilt*(offset/2),1,size,c);
                }
        }
    }
    static int[] boxcol={0xe4a05d,0xf4bb71,0xd78947,0xffd28a,0x60c5bd,0xda8053,0xf3e7c3};
    static bool registrar; static List<string> reservas=new List<string>();
    static void Box(double x,double y,double z,double w=8,double d=7,double h=8,int type=0){
        if(registrar){ reservas.Add(FormattableString.Invariant($"[{x},{y},{z},{w},{d},{h},{type}]")); return; }
        int c=boxcol[type%boxcol.Length],tape=type==4?0xc3f3de:0xffe0a2;
        B(x,y,w,d,z,h,hi(c,.22),c,shade(c,.29),shade(c,.69));
        T(x+w/2-1,y+.5,1.5,d-.5,z+h,tape);
        F(x+w/2-1,y+d,z+h-3,1.5,3,tape);
        if(w>5&&h>=6){
            F(x+1,y+d,z+2,2.5,2,white);F(x+1.5,y+d,z+2,.5,1,iron);
            S(x+w,y+1,z+2,1,2,shade(c,.54));S(x+w,y+2.5,z+2,1,2,shade(c,.54));
        }
    }
    static void Pallet(int x,int y,int z,int w=18,int d=14){
        B(x,y,w,d,z,1,0xb27b51,0x815137,0x603c30,0x533b35);
        for(int i=0;i<3;i++)B(x+(w-3)*i/2,y,3,d,z+1,2,0xe3a060,0xbc7c40,0x865539);
        for(int j=0;j<d;j+=3)B(x,y+j,w,2,z+3,1,0xf3bf77,0xd79a54,0x976144);
    }
    static void Load(int x,int y,int z,int n,int type=1){
        Pallet(x-9,y-7,z);
        for(int i=0;i<n;i++){
            int k=i%3;
            Box(x-8+k*5.5,y-6+(i/3)*6,z+4,5,5,8,(type+k%2)%7);
        }
    }
    static void Main(){Port();registrar=true;Warehouse();Equipment();Vehicles();Characters();Icons();File.WriteAllText("data/reservas.json","["+string.Join(",",reservas)+"]");Modulos();Curvas();Filiais();}
}
