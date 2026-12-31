using System;
using static System.Math;
partial class Art {
    static void Cidade(int bairro){
        rect(0,0,W,H,0x9ca6a7);
        for(int x=-410;x<560;x+=16)for(int y=-400;y<550;y+=16) {
            T(x,y,16,16,-12,pick(0x9da7ab,0x9ba7a8,0xa1aaa9,0xa0aaaa));
            wire(x,y,-12,x+16,y,-12,0x909ba1);wire(x,y,-12,x,y+16,-12,0x909ba1);
        }
        // Ruas transversais, meios-fios e travessias.
        foreach(int a in new[]{-78,233}){
            T(a,-390,40,850,-12,0x435668);
            foreach(int k in new[]{a-3,a+40})B(k,-310,3,520,-13,2,0xe0d6ba,steel,iron);
            for(int y=-350;y<224;y+=16)T(a+20,y,1,8,-12,0xffce62);
            for(int i=2;i<39;i+=5)T(a+i,193,2,11,-12,white);
        }
        T(-360,-78,870,43,-12,0x465569);
        for(int x=-350;x<460;x+=16)T(x,-57,9,1,-12,white);
        for(int j=0;j<3;j++)for(int i=-3;i<10;i++){
            int x= -67+i*54,y=-240+j*54;
            Predio(x,y,bairro);
        }
        for(int i=-3;i<8;i++)for(int j=0;j<3;j++){
            int y=-32+i*54;
            if(y>188)continue;
            Predio(-246+j*54,y,bairro);
            Predio(288+j*54,y,bairro);
        }
        for(int x=-52;x<326;x+=68){
            if(bairro==3||x%3==0)Palm(x,-83,44+R(18));else StreetLight(x,-83);
        }
        for(int y=-18;y<197;y+=54){
            B(-90,y,4,50,-12,6,0xe5dbbd,0xcda884,0xa78c7d,iron);
            for(int j=0;j<46;j+=6){var p=I(-90,y+j,-7);Bush(p.x,p.y,14,7);}
            if(bairro==3||y%4==0)Palm(-90,y+4,58);else StreetLight(-84,y+5);
            StreetLight(283,y+5);
        }
    }
    static void Predio(int x,int y,int bairro){
        int n=bairro==2?2+R(3):bairro==3?1:1+R(2);
        int h=n*26+5,c=pick(0xe8ad74,0xe4c8a1,0x95bdba,0xc9d0bc,0x80a8bc,0xf7da96);
        int telha=bairro==2?0x94a9ae:pick(0xbb6043,0xd6804c,0xc45437);
        sh(x,y,43,42,-12,0x728394);
        B(x,y,42,40,-12,h,c,c,shade(c,.25),iron);
        for(int i=0;i<n;i++){
            int z=i*26-5;
            for(int j=0;j<3;j++){
                int d=4+13*j,vidro=pick(0x376176,0x365668,0x2b4e5f);
                F(x+d,y+40,z,9,12,white);F(x+d+1,y+40,z+1,7,10,vidro);
                F(x+d+1,y+40,z+8,7,3,0x7aa3a7);F(x+d+4,y+40,z+1,1,10,lite);
                S(x+42,y+d,z,8,12,shade(c,.45));S(x+42,y+d+1,z+1,6,10,vidro);
                S(x+42,y+d+1,z+7,6,3,0x6a91a0);S(x+42,y+d+4,z+1,.6,10,lite);
            }
            if(i==0){
                F(x+4,y+40,-12,12,19,iron);F(x+5,y+40,-11,10,17,dark);
                S(x+42,y+16,-12,21,20,ink);
                for(int j=0;j<9;j++)S(x+42,y+17,-11+j*2,19,2,j%2==0?steel:0x889da3);
                B(x+42,y+14,4,25,9,3,bairro==2?teal:telha);
                for(int j=0;j<23;j+=5)S(x+46,y+15+j,9,2,3,white);
            }
            if(bairro==2)B(x-1,y-1,44,42,z+14,2,0xd8e0cc,0x82969b,iron);
        }
        int r=h-12;
        B(x-2,y-2,46,44,r,3,telha,shade(telha),shade(telha,.4),iron);
        if(bairro!=2){
            for(int j=0;j<11;j++){
                T(x+j*2-2,y-2,2,44,r+3+j,hi(telha,.07));
                T(x+42-j*2,y-2,2,44,r+3+j,shade(telha,.1));
                F(x+j*2-2,y+42,r+3,2,j,telha);F(x+42-j*2,y+42,r+3,2,j,shade(telha,.1));
            }
            B(x+20,y-2,2,44,r+3,11,hi(telha),telha,shade(telha,.2));
            for(int j=0;j<44;j+=3){
                wire(x-2,y-2+j,r+3,x+20,y-2+j,r+14,hi(telha,.3));
                wire(x+22,y-2+j,r+14,x+44,y-2+j,r+3,shade(telha,.28));
            }
        }else{
            B(x+5,y+6,17,13,r+3,9,0xe7e2cf,0x93a8ad,steel,iron);
            for(int j=0;j<4;j++)S(x+22,y+7,r+4+j*2,11,1,iron);
        }
        if(bairro==3){var p=I(x+43,y+44,-11);Bush(p.x,p.y,17,11);Palm(x+3,y+47,40);}
    }
    static void Filiais(){
        for(int b=1;b<=3;b++){Port(b);Warehouse(b);}
        for(int k=0;k<=8;k++){
            Begin(164,164,82,112);
            if(k==0){
                B(-20,6,40,6,-12,12,iron,0x30475a,dark,ink);
                F(-19,12,-10,38,8,0x223847);
                Label("DOCA",I(-9,12,-2),1,white,1);
                for(int j=-20;j<18;j+=4)T(j,6,2,6,0,sun);
                foreach(int i in new[]{-17,17}){
                    B(i,-6,2,15,0,3,sun,red,red,iron);
                    B(i,6,2,2,0,16,steel,ink,iron,ink);
                    B(i,6,2,2,15,3,white,0x66fccc,teal,iron);
                }
                T(-12,-7,24,16,0,steel);
                for(int j=-6;j<9;j+=2)T(-12,j,24,1,0,iron);
            }else if(k==1){
                sh(-18,-7,35,14);
                foreach(int i in new[]{-18,16})B(i,-8,2,2,0,57,steel,iron,dark,ink);
                for(int z=1;z<58;z+=18){
                    B(-18,-7,36,15,z,2,0x718994,0xea7029,red,ink);
                    F(-16,8,z+1,32,1,sun);
                    for(int j=-15;j<16;j+=5)T(j,-6,1,12,z+2,0x4d6f85);
                    F(-1,8,z,4,2,white);
                    if(z>40)continue;
                    wire(17,-6,z,17,7,z+17,iron,2);wire(17,7,z,17,-6,z+17,iron,2);
                }
                foreach(int i in new[]{-18,16}){
                    B(i,6,2,2,0,58,steel,0x40667e,dark,ink);
                    B(i-1,6,4,2,0,5,sun,0xe47b24,red,iron);
                }
            }else if(k==2){
                sh(-18,-6,36,12);
                foreach(int x in new[]{-17,14})foreach(int y in new[]{-6,5})B(x,y,2,2,0,9,iron,dark,steel,ink);
                B(-19,-6,38,13,7,4,ink,teal,dark,ink);
                for(int x=-18;x<19;x+=3)T(x,-5,1,11,11,steel);
                for(int x=-18;x<19;x+=8)F(x,7,8,3,2,sun);
                foreach(int i in new[]{-1,1})wire(i*3,-3,12,i*3+3,0,12,0x84e4c7,2);
                B(-12,-6,3,1,11,14,teal,iron,ink);B(-12,-6,3,13,24,2,0x82b7b5,teal,dark,ink);
                B(-12,6,3,1,11,14,teal,iron,ink);
            }else if(k==3){
                sh(-8,-8,15,24);Lift(1,false);Lift(1,true);
            }else if(k==4||k==5||k==7){
                int w=k==4?17:8;
                sh(-w,-7,w*2,15);
                foreach(int i in new[]{-w,w-3})B(i,-6,3,13,0,12,iron,0x568197,iron,ink);
                B(-w,-7,2*w,15,11,2,0xe1b67e,0xae7955,0x835948,ink);
                B(-5,-4,10,4,13,2,steel,iron,ink);
                B(-7,-4,14,2,15,12,steel,dark,ink,ink);
                F(-6,-2,16,12,10,k==7?0x534781:teal);
                for(int j=0;j<4;j++)F(-5,-2,17+j*2,4+j,1,j%2==0?white:0x67efca);
                B(-5,2,10,4,13,1,steel,dark,iron);
                if(k==4){
                    B(-16,-5,6,9,13,7,0xe4ede4,steel,iron,ink);
                    B(10,-3,5,7,13,2,white,lite,steel);
                    B(-5,9,11,10,0,7,teal,dark,iron,ink);B(-5,17,11,2,5,15,steel,teal,dark,ink);
                }
            }else if(k==6){
                sh(-4,-4,8,8);B(-4,-4,8,8,0,4,steel,iron,dark,ink);
                B(-1,-1,2,2,4,31,lite,steel,iron,ink);
                B(-3,-3,6,10,34,5,white,ink,steel,ink);
                F(-1,7,35,2,3,teal);S(3,4,36,1,1,red);
            }else{
                B(-12,-12,24,24,0,4,lite,steel,iron,ink);
                T(-10,-10,20,20,4,teal);T(-2,-8,4,16,4,white);T(-8,-2,16,4,4,white);
            }
            Save("item"+k);
        }
    }
}
