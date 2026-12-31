using System;
using static System.Math;
partial class Art {
    static void Moto(){
        Begin(curva==null?110:144,92,72,39);
        sh(-3,1,8,24,-12,0x617383);
        foreach(int j in new[]{3,22}){var p=I(2,j,-6);ellipse(p.x,p.y,6,7,ink);ellipse(p.x,p.y,3,4,steel);ellipse(p.x,p.y,2,2,iron);}
        B(-3,4,6,14,-5,6,red,0xec5525,0xa63726,ink);
        B(-3,1,6,9,0,1,iron,ink,dark,ink);
        B(-2,15,4,5,2,5,sun,red,0xbf4121,ink);
        wire(2,22,-6,2,16,8,steel,2);wire(-4,16,8,4,16,8,ink,2);
        B(-2,18,4,2,4,4,white,0xffdf92,sun,ink);
        B(-5,0,10,8,2,2,0xc8d2bf,iron,dark,ink);
        Save("moto");
        B(-5,0,10,8,4,11,0xffd261,sun,red,ink);
        S(5,1,8,6,2,white);
        Save("moto_bau");
    }
    static void Modulos(){
        Moto();
        Begin(318,262,222,76);
        B(-12,0,24,56,-1,2,0x917154,iron,dark,ink);
        for(int j=1;j<56;j+=4){
            T(-11,j,22,3,1,0xbd9868);
            T(-11,j,1,3,1,0xf1be37);
            T(10,j,1,3,1,0xf1be37);
        }
        Save("assoalho");
        Begin(318,262,222,76);
        B(-12,0,1,56,1,36,white,lite,0x648393,ink);
        for(int j=0;j<55;j+=6) S(-11,j,2,1,34,0x92aeba);
        B(-11,55,23,1,1,36,white,0x648393,iron,ink);
        F(-10,56,29,20,2,0x9cd9ce);
        for(int j=0;j<7;j++)F(-10+j*3,56,30,1,1,white);
        Save("paredes");
        Begin(318,262,222,76);
        S(12,0,1,56,36,0xc2f2e9);
        Save("lateral");
        Begin(318,262,222,76);
        T(-12,0,24,56,39,white);
        Save("teto");
        Begin(318,262,222,76);
        foreach(int x in new[]{-12,11}){
            B(x,0,1,1,0,37,white,steel,dark,ink);
            F(x,1,2,1,3,0xfb6130);F(x,1,31,1,2,sun);
        }
        for(int j=1;j<55;j+=6)S(12,j,0,3,1,white);
        Save("portas");
        for(int i=0;i<5;i++){
            Begin(40,40,20,25);Box(-3,-4,0,5+i%2,7,6+i%3,i);Save("volume"+i);
        }
        for(int i=0;i<4;i++){
            Begin(56,64,28,41);
            if(i<=1){
                B(-6,-6,12,12,0,i==0?17:25,0xffbe62,0xd78248,0x824f3c,ink);
                for(int j=0;j<=i;j++)for(int x=-4;x<5;x+=4)F(x,6,4+j*9,2,5,0x9bd6df);
                B(-7,-7,14,14,i==0?16:24,2,lite,iron,dark,ink);
            }
            if(i==2){B(0,0,1,1,0,19,iron,iron,ink);B(-2,-2,4,3,15,12,dark,ink,iron,ink);F(-1,1,17,2,2,0x4ae6aa);F(-1,1,23,2,2,red);}
            if(i==3){B(-10,-4,20,8,0,2,lite,iron,steel,ink);for(int x=-10;x<11;x+=5) B(x,4,1,1,2,4,sun,iron,dark);wire(-10,4,6,10,4,6,sun);}
            Save("urbano"+i);
        }
    }
}
