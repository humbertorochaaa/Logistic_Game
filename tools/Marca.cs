using System;
using System.IO;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Reflection;

[assembly: AssemblyTitle("Logistics Empire")]
[assembly: AssemblyDescription("Logistics Empire - Santos & São Vicente")]
[assembly: AssemblyCompany("Logistics Empire")]
[assembly: AssemblyProduct("Logistics Empire")]
[assembly: AssemblyVersion("0.5.2.0")]
[assembly: AssemblyFileVersion("0.5.2.0")]

class Marca {
    // Aplicar os recursos do projeto somente na cópia de exportação, antes do PCK.
    [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)]
    static extern IntPtr BeginUpdateResource(string path,bool delete);
    [DllImport("kernel32.dll",SetLastError=true)]
    static extern bool EndUpdateResource(IntPtr file,bool discard);
    [DllImport("kernel32.dll",SetLastError=true)]
    static extern bool UpdateResource(IntPtr file,IntPtr type,IntPtr name,ushort lang,byte[] value,uint size);
    [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)]
    static extern IntPtr LoadLibraryEx(string path,IntPtr handle,uint flags);
    [DllImport("kernel32.dll")]
    static extern bool FreeLibrary(IntPtr ptr);
    delegate bool Visit(IntPtr mod,IntPtr type,IntPtr name,ushort lang,IntPtr param);
    [DllImport("kernel32.dll",CharSet=CharSet.Unicode)]
    static extern bool EnumResourceLanguages(IntPtr lib,IntPtr type,IntPtr name,Visit proc,IntPtr param);
    [DllImport("kernel32.dll",CharSet=CharSet.Unicode)]
    static extern IntPtr FindResource(IntPtr lib,IntPtr name,IntPtr type);
    [DllImport("kernel32.dll")]static extern IntPtr LoadResource(IntPtr lib,IntPtr info);
    [DllImport("kernel32.dll")]static extern IntPtr LockResource(IntPtr res);
    [DllImport("kernel32.dll")]static extern uint SizeofResource(IntPtr lib,IntPtr info);
    static byte[] Bytes(IntPtr lib,int type,int name){
        var r=FindResource(lib,(IntPtr)name,(IntPtr)type);
        var data=new byte[SizeofResource(lib,r)];
        if(data.Length==0)throw new Exception("Recurso não encontrado");
        Marshal.Copy(LockResource(LoadResource(lib,r)),data,0,data.Length);
        return data;
    }
    static void Main(string[] args){
        string modelo=Path.GetFullPath(args[0]);
        var src=LoadLibraryEx(Assembly.GetExecutingAssembly().Location,IntPtr.Zero,2);
        var dst=LoadLibraryEx(modelo,IntPtr.Zero,2);
        var grupo=Bytes(src,14,32512);
        int id=BitConverter.ToUInt16(grupo,18);
        var dados=Bytes(src,3,id);
        var versao=Bytes(src,16,1);
        FreeLibrary(src);
        ushort idioma=1033,idiomaV=1033;
        EnumResourceLanguages(dst,(IntPtr)14,(IntPtr)1,(a,b,c,l,e)=>{idioma=l;return false;},IntPtr.Zero);
        EnumResourceLanguages(dst,(IntPtr)16,(IntPtr)1,(a,b,c,l,e)=>{idiomaV=l;return false;},IntPtr.Zero);
        FreeLibrary(dst);
        var file=BeginUpdateResource(modelo,false);
        if(file==IntPtr.Zero)throw new Win32Exception();
        bool ok=UpdateResource(file,(IntPtr)3,(IntPtr)id,idioma,dados,(uint)dados.Length)
            &&UpdateResource(file,(IntPtr)14,(IntPtr)1,idioma,grupo,(uint)grupo.Length)
            &&UpdateResource(file,(IntPtr)16,(IntPtr)1,idiomaV,versao,(uint)versao.Length);
        if(!EndUpdateResource(file,!ok)||!ok)throw new Win32Exception();
    }
}
