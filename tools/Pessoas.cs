using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using static System.Math;
partial class Art {
    static void Worker(int id,int f,int pose){
        bool back=f<2;int dx=f%2==0?-1:1;
        int step=pose%6;
        int stride=new[]{0,2,4,1,-2,-4}[step],dy=step==1||step==4?-1:0;
        bool holding=pose>=6&&pose<12;
        if(pose>=12){stride=0;dy=pose==12?3:0;}
        int x=24,y=41+dy;
        int skin=new[]{0xf2a569,0xb96b44,0xf8b27a,0x995437,0xf3b674}[id];
        int cloth=new[]{0x247a91,0x285a7c,0xe97026,0x1e8896,0x375476}[id];
        int vest=new[]{0xff9428,0xffb525,0xffb639,0xd7ef64,0x52c8bb}[id];
        int cap=new[]{0xffbc27,0xff7920,0xfecc34,0xffedc1,0x31b6bb}[id];
        int hair=id==1||id==4?0x472e2b:0x2a2830;
        // Passada e botas com sola
        foreach(int k in new[]{-1,1}){
            int a=x+k*3+stride*k*dx,b=y-1+(back?-1:1)*stride*k/2;
            if((step==1&&k==1)||(step==4&&k==-1))b-=2;
            if(pose==12)b-=3;
            line(x+k*2,y-11,a,b-2,ink,6);line(x+k*2,y-11,a,b-2,k==1?0x345570:0x40627e,4);
            rect(a-3+dx,b-3,7,4,ink);rect(a-2+dx,b-2,4,1,0x5c6c77);
        }
        rect(x-6,y-21,13,13,ink);rect(x-5,y-20,11,11,cloth);
        rect(x-5,y-20,11,9,vest);rect(x+3,y-20,3,9,shade(vest));
        rect(x-5,y-14,11,2,white);
        if(!back)rect(x+dx-1,y-21,3,10,cloth);
        else{rect(x-3,y-18,7,3,ink);rect(x-2,y-17,4,1,white);}
        rect(x-5,y-10,11,1,0x243147);rect(x-2,y-10,3,1,steel);
        foreach(int k in new[]{-1,1}){
            int a=x+k*6-stride*k*dx,b=y-11;
            if(holding||pose>=12){
                a=x+dx*(k==dx?11:3);b=y-(pose==12?7:pose==13?18:13);
            }
            line(x+5*k,y-18,a,b,ink,5);line(x+5*k,y-18,a,b,cloth,3);
            rect(a-2,b-2,5,5,ink);rect(a-1,b-2,3,4,skin);
        }
        int u=x+dx,v=y-25;
        ellipse(u,v,7,7,ink);rect(u-6,v-3,13,8,hair);
        if(!back){
            rect(u-5+(dx==1?2:0),v-3,10,9,skin);
            rect(u-4+(dx==1?2:0),v+5,8,1,shade(skin));
            rect(u+5*dx,v+1,2,2,hi(skin));rect(u-1*dx,v,2,2,ink);rect(u+4*dx,v,1,2,ink);
            rect(u-6*dx-1,v,3,3,skin);
        }else{
            rect(u+5*dx,v,2,3,skin);rect(u-5,v+2,10,3,shade(hair,.3));
        }
        if(id==1||id==3){ellipse(u-6*dx,v+3,3,5,hair);rect(u-6*dx-2,v+3,5,1,red);}
        // Capacete com aba e nervura
        ellipse(u,v-4,8,6,ink);ellipse(u,v-4,7,5,cap);
        rect(u-7,v-5,3,4,hi(cap,.4));rect(u+4,v-6,3,6,shade(cap));
        rect(u-2,v-9,3,6,hi(cap,.38));
        rect(u-8+dx,v-3,17,3,ink);rect(u-7+dx,v-3,15,2,shade(cap,.17));
        if(back)rect(u-4,v-2,8,1,ink);
        if(holding){
            int m=x+dx*7,n=y-12;
            poly(0xfad187,new P(m-8,n-5),new P(m,n-9),new P(m+8,n-5),new P(m,n-1));
            poly(0xde9142,new P(m-8,n-5),new P(m,n-1),new P(m,n+7),new P(m-8,n+3));
            poly(0xaa6536,new P(m+8,n-5),new P(m,n-1),new P(m,n+7),new P(m+8,n+3));
            line(m-4,n-7,m+4,n-3,white,2);rect(m-6,n,3,2,white);
            rect(m-5*dx-1,n+2,4,3,skin);
        }
        if(pose==13){rect(x+dx*11-3,y-22,6,6,ink);rect(x+dx*11-2,y-21,4,3,0x6effd7);}
    }
    static void Characters(){
        Begin(48*14,48*20);
        var canvas=im;
        for(int id=0;id<5;id++)for(int f=0;f<4;f++)for(int pose=0;pose<14;pose++){
            Begin(48,48);
            Worker(id,f,pose);
            var sprite=im;
            im=canvas;W=48*14;H=48*20;
            Blit(sprite,48,pose*48,(id*4+f)*48);
        }
        Save("equipe");
    }
    static void Icons(){
        Begin(64,64,32,33);
        for(int y=0;y<64;y++)for(int x=0;x<64;x++)if(Pow(Max(0,Abs(x-31.5)-19),2)+Pow(Max(0,Abs(y-31.5)-19),2)<148)dot(x,y,0x112c3f);
        B(-6,-6,12,12,-13,26,0xffdf79,0xffac30,0xe86622,ink);
        T(-6,-2,12,3,13,white);S(6,-2,5,3,8,white);F(-4,6,-9,5,4,white);
        Save("icone");
        using(var b=BitmapOf())using(var mem=new MemoryStream()){
            b.Save(mem,ImageFormat.Png);
            using(var bw=new BinaryWriter(File.Create("tools/Logistics.ico"))){
                bw.Write((short)0);bw.Write((short)1);bw.Write((short)1);
                bw.Write((byte)64);bw.Write((byte)64);bw.Write((short)0);bw.Write((short)1);
                bw.Write((short)32);bw.Write((int)mem.Length);bw.Write(22);bw.Write(mem.ToArray());
            }
        }
    }
}
