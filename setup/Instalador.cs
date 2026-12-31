using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Security.Cryptography;
using System.Windows.Forms;
using Microsoft.Win32;
[assembly:AssemblyTitle("Logistics Empire • Instalação")]
[assembly:AssemblyCompany("Logistics Empire")]
[assembly:AssemblyProduct("Logistics Empire")]
[assembly:AssemblyVersion("0.5.1.0")]

internal static class Pacote {
    internal const string Nome = "Logistics Empire - Santos & São Vicente";
    internal const string Chave = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\LogisticsEmpireSV";
    internal const string Jogo = "LogisticsEmpire.exe";
    internal const string Removedor = "Remover.exe";
    internal static readonly string Dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"Programs","LogisticsEmpire");
    internal static readonly string Menu = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs),Nome+".lnk");
    internal static readonly string Mesa = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory),Nome+".lnk");
    internal static string[] Arquivos = {Jogo,Removedor,@"docs\lore.md",@"docs\tecnica.md",@"docs\arte.md",@"docs\animacoes.md",@"docs\jogar.md",@"docs\geografia.md",@"docs\legislacao.md",@"docs\economia.md",@"docs\testes.md",@"docs\historico.md"};
    internal static void Atalho(string arquivo,string destino,bool criar) {
        var t=Type.GetTypeFromProgID("WScript.Shell",true);
        dynamic shell=Activator.CreateInstance(t);
        dynamic lnk=shell.CreateShortcut(arquivo);
        if(criar){
            if(File.Exists(arquivo)&&!String.Equals(lnk.TargetPath,destino,StringComparison.OrdinalIgnoreCase))
                throw new IOException("Já existe um atalho com este nome para outro programa.");
            lnk.TargetPath=destino;
            lnk.WorkingDirectory=Path.GetDirectoryName(destino);
            lnk.Description=Nome;
            lnk.IconLocation=destino+",0";
            lnk.Save();
        } else if(File.Exists(arquivo)&&String.Equals(lnk.TargetPath,destino,StringComparison.OrdinalIgnoreCase)){
            File.Delete(arquivo);
        }
    }
    internal static void Tirar(string pasta,bool teste) {
        var alvo=Path.Combine(pasta,Jogo);
        if(!teste) {
            Atalho(Menu,alvo,false);Atalho(Mesa,alvo,false);
        } else Atalho(Path.Combine(pasta,"Verificar.lnk"),alvo,false);
        foreach(string item in Arquivos){
            var nome=Path.Combine(pasta,item);
            if(item!=Removedor||teste) File.Delete(nome);
        }
        var docs=Path.Combine(pasta,"docs");
        if(Directory.Exists(docs)&&!Directory.EnumerateFileSystemEntries(docs).Any())Directory.Delete(docs);
        if(!teste) Registry.CurrentUser.DeleteSubKey(Chave,false);
        if(!teste){
            try { File.Delete(Path.Combine(pasta,Removedor)); } catch(IOException){} catch(UnauthorizedAccessException){}
        }
        if(Directory.Exists(pasta)&&!Directory.EnumerateFileSystemEntries(pasta).Any()) Directory.Delete(pasta);
    }
}
#if REMOVER
class Remover {
    [STAThread]static int Main(){
        Application.EnableVisualStyles();
        if(MessageBox.Show("Remover o jogo, a documentação e os atalhos deste usuário?",Pacote.Nome,MessageBoxButtons.YesNo,MessageBoxIcon.Question)!=DialogResult.Yes) return 0;
        try {
            Pacote.Tirar(Pacote.Dir,false);
            MessageBox.Show("Jogo removido.",Pacote.Nome);
            return 0;
        } catch(Exception e){
            MessageBox.Show("Feche o jogo antes de remover.\n"+e.Message,Pacote.Nome); return 1;
        }
    }
}
#else
class Instalador:Form {
    CheckBox mesa,abrir;
    Button ok,sair;
    Label estado;
    bool finalizado=false;
    static readonly Color Azul=Color.FromArgb(16,41,57),Menta=Color.FromArgb(96,232,187),Ouro=Color.FromArgb(255,190,64);
    T Add<T>(T c,string texto,int x,int y,int w,int h,float tam,bool bold=false) where T:Control {
        c.SetBounds(x,y,w,h);c.Text=texto;c.ForeColor=Color.White;
        c.Font=new Font("Segoe UI",tam,bold?FontStyle.Bold:FontStyle.Regular,GraphicsUnit.Pixel);
        Controls.Add(c);
        return c;
    }
    Instalador(){
        Text="Instalar • "+Pacote.Nome;
        AutoScaleMode=AutoScaleMode.None;
        StartPosition=FormStartPosition.CenterScreen;FormBorderStyle=FormBorderStyle.FixedDialog;
        MaximizeBox=false;MinimizeBox=false;
        ClientSize=new Size(620,460);BackColor=Azul;
        Icon=Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        var imagem=Assembly.GetExecutingAssembly().GetManifestResourceStream("Terminal.png");
        var banner=Add(new PictureBox(),"",0,0,620,149,15);
        var foto=Image.FromStream(imagem);
        var corte=new Bitmap(620,149);
        using(var g=Graphics.FromImage(corte)){
            g.InterpolationMode=System.Drawing.Drawing2D.InterpolationMode.NearestNeighbor;
            g.DrawImage(foto,new Rectangle(0,0,620,149),new Rectangle(214,221,1110,267),GraphicsUnit.Pixel);
        }
        banner.Image=corte;
        Add(new Label(),"Logistics Empire",29,162,475,41,29,true);
        Add(new Label(),"SANTOS && SÃO VICENTE     /     WINDOWS x64     /     0.5.1",31,204,553,26,14,true).ForeColor=Menta;
        Add(new Label(),"Instalação para o usuário atual",31,243,555,24,16,true);
        Add(new Label(),Pacote.Dir,31,269,565,40,14).ForeColor=Color.FromArgb(193,215,224);
        mesa=Add(new CheckBox(),"Criar atalho na área de trabalho",31,306,530,25,15);
        mesa.Checked=true;
        abrir=Add(new CheckBox(),"Abrir o jogo ao concluir",31,335,530,25,15);
        abrir.Checked=true;
        estado=Add(new Label(),"O jogo inclui o manual e os documentos do projeto.",31,365,565,26,14);
        estado.ForeColor=Menta;
        sair=Add(new Button(),"Cancelar",315,400,125,40,16,true);
        sair.FlatStyle=FlatStyle.Flat;
        sair.Click+=delegate{Close();};
        ok=Add(new Button(),"Instalar",454,400,137,40,16,true);
        ok.BackColor=Ouro;ok.ForeColor=Azul;ok.FlatStyle=FlatStyle.Flat;ok.FlatAppearance.BorderSize=0;
        ok.Click+=delegate{Instalar();};
        AcceptButton=ok; CancelButton=sair;
    }
    static string Hash(string file){
        using(var hash=SHA256.Create())using(var fs=File.OpenRead(file))return BitConverter.ToString(hash.ComputeHash(fs)).Replace("-","");
    }
    static void Extrair(string pasta,bool teste,bool desktop){
        Directory.CreateDirectory(pasta);
        var alvo=Path.Combine(pasta,Pacote.Jogo);
        if(File.Exists(alvo)&&FileVersionInfo.GetVersionInfo(alvo).ProductName!="Logistics Empire")
            throw new IOException("Há outro aplicativo na pasta de destino.");
        var docs=Path.Combine(pasta,"docs");
        Directory.CreateDirectory(docs);
        foreach(string d in new[]{pasta,docs}) if((File.GetAttributes(d)&FileAttributes.ReparsePoint)!=0)throw new IOException("Destino redirecionado.");
        using(var zip=new ZipArchive(Assembly.GetExecutingAssembly().GetManifestResourceStream("Jogo.zip"),ZipArchiveMode.Read)){
            foreach(var item in Pacote.Arquivos){
                var entry=zip.Entries.Single(a=>a.FullName.Replace('/','\\')==item);
                var dest=Path.Combine(pasta,item);
                string temporario=dest+"."+Guid.NewGuid().ToString("N")+".novo";
                try{
                    entry.ExtractToFile(temporario);
                    if(item==Pacote.Jogo&&Hash(temporario)!=Assinatura.SHA)throw new IOException("O executável extraído está incompleto.");
                    if(File.Exists(dest)) File.Replace(temporario,dest,null);
                    else File.Move(temporario,dest);
                } finally { if(File.Exists(temporario))File.Delete(temporario); }
            }
        }
        if(teste){
            Pacote.Atalho(Path.Combine(pasta,"Verificar.lnk"),alvo,true);
            return;
        }
        using(var chave=Registry.CurrentUser.CreateSubKey(Pacote.Chave)){
            chave.SetValue("DisplayName",Pacote.Nome);
            chave.SetValue("DisplayIcon",alvo);
            chave.SetValue("DisplayVersion","0.5.1");
            chave.SetValue("Publisher","Logistics Empire");
            chave.SetValue("InstallLocation",pasta);
            chave.SetValue("EstimatedSize",102500);
            chave.SetValue("UninstallString","\""+Path.Combine(pasta,Pacote.Removedor)+"\"");
            chave.SetValue("NoModify",1);
            chave.SetValue("NoRepair",1);
        }
        Pacote.Atalho(Pacote.Menu,alvo,true);
        if(desktop) Pacote.Atalho(Pacote.Mesa,alvo,true);
    }
    void Instalar(){
        if(finalizado){Close();return;}
        ok.Enabled=sair.Enabled=false;estado.Text="Extraindo e verificando os arquivos…";Refresh();
        try {
            Extrair(Pacote.Dir,false,mesa.Checked);
            finalizado=true;
            estado.Text="Instalação concluída. O jogo está no menu Iniciar.";
            ok.Text="Concluir";sair.Visible=false;
            if(abrir.Checked){
                Process.Start(Path.Combine(Pacote.Dir,Pacote.Jogo));Close();
            }
        } catch(Exception e) {
            estado.Text="Confira a pasta de instalação e feche o jogo, se estiver aberto.";
            MessageBox.Show(e.Message,Text,MessageBoxButtons.OK,MessageBoxIcon.Error);
        } finally{ok.Enabled=sair.Enabled=true;}
    }
    [STAThread]static int Main(string[] args){
        Application.EnableVisualStyles();Application.SetCompatibleTextRenderingDefault(false);
        if(args.Length==1&&args[0]=="--verificar"){
            var teste=Path.Combine(Path.GetTempPath(),"LogisticsTeste-"+Guid.NewGuid().ToString("N"));
            var log=Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"teste_instalador.log");
            try{
                using(var janela=new Instalador()){
                    janela.ShowInTaskbar=false;
                    janela.Opacity=0;
                    janela.Show();
                    Application.DoEvents();
                    using(var b=new Bitmap(janela.Width,janela.Height)){
                        janela.DrawToBitmap(b,new Rectangle(0,0,janela.Width,janela.Height));
                        b.Save(Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"Instalador.png"),System.Drawing.Imaging.ImageFormat.Png);
                    }
                }
                Extrair(teste,true,false);
                Extrair(teste,true,false);
                string sha=Hash(Path.Combine(teste,Pacote.Jogo));
                if(!File.Exists(Path.Combine(teste,"Verificar.lnk")))throw new IOException("Atalho ausente");
                Pacote.Tirar(teste,true);
                if(Directory.Exists(teste))throw new IOException("Arquivos residuais na verificação");
                File.WriteAllText(log,"OK | extração, reinstalação, atalho local e limpeza | SHA-256 "+sha);
                return 0;
            }catch(Exception e){File.WriteAllText(log,e.ToString());return 1;}
        }
        Application.Run(new Instalador());
        return 0;
    }
}
#endif



