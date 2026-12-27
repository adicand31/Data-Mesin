
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main()=>runApp(const MyApp());
class MyApp extends StatelessWidget{const MyApp({super.key});@override Widget build(BuildContext c)=>MaterialApp(debugShowCheckedModeBanner:false,title:'Data Mesin',theme:ThemeData(colorSchemeSeed:Colors.blue,useMaterial3:true),home:const Home());}
class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_S();}
class _S extends State<Home>{
int tab=0;String q='',qCat='',filterJenis='Semua',filterCat='Semua';bool simple=true;
List<Map<String,dynamic>> mesin=[{'nama':'TCF 1','area':'Panel Room'},{'nama':'TCF 2','area':'Panel Room'},{'nama':'TCF 3','area':'Panel Room'},{'nama':'Mesin Sera 1','area':'Produksi'}];
List<Map<String,dynamic>> part=[
{'nama':'Bearing','kode':'602','stok':10,'min':3,'maks':15,'lokasi':'Rak B1','jenis':'Sparepart Mesin','mesin':['TCF 1','TCF 2','TCF 3'],'terakhir':'-'},
{'nama':'Kabel PROFIBUS','kode':'6XV1830','stok':2,'min':5,'maks':10,'lokasi':'Rak K2','jenis':'Sparepart Mesin','mesin':['TCF 1','TCF 2','TCF 3'],'terakhir':'-'},
{'nama':'Sensor Suhu PT100','kode':'PT100','stok':0,'min':2,'maks':4,'lokasi':'Rak S3','jenis':'Sparepart Mesin','mesin':['TCF 1','TCF 2','TCF 3'],'terakhir':'-'},
{'nama':'Mouse','kode':'USB','stok':3,'min':2,'maks':5,'lokasi':'Gudang','jenis':'Perlengkapan Umum','mesin':[],'terakhir':'-'},
{'nama':'Keyboard','kode':'USB','stok':2,'min':1,'maks':4,'lokasi':'Gudang','jenis':'Perlengkapan Umum','mesin':[],'terakhir':'-'},
{'nama':'Vacuum Cleaner','kode':'VC-01','stok':1,'min':1,'maks':2,'lokasi':'Gudang','jenis':'Perlengkapan Umum','mesin':[],'terakhir':'-'}];
List<Map<String,dynamic>> kendala=[{'mesin':'TCF 2','judul':'Alarm PROFIBUS','detail':'Muncul saat suhu panel naik','tanggal':'2026-12-20'}];
List<Map<String,dynamic>> catatan=[
{'judul':'Cara Pasang Bearing','kategori':'Cara Pasang','isi':'1. Matikan mesin\n2. Lepas cover\n3. Pasang bearing baru\n4. Cek putaran','tanggal':'2026-12-27'},
{'judul':'Cara Setting Sensor','kategori':'Cara Setting','isi':'1. Masuk menu setting\n2. Atur nilai\n3. Simpan','tanggal':'2026-12-27'}];
@override void initState(){super.initState();load();}
Future<void> load()async{final p=await SharedPreferences.getInstance();final s=p.getString('dataMesinV2');if(s!=null){final d=jsonDecode(s);setState((){mesin=List<Map<String,dynamic>>.from(d['mesin']);part=List<Map<String,dynamic>>.from(d['part']);kendala=List<Map<String,dynamic>>.from(d['kendala']);catatan=List<Map<String,dynamic>>.from(d['catatan']);});}}
Future<void> save()async{final p=await SharedPreferences.getInstance();await p.setString('dataMesinV2',jsonEncode({'mesin':mesin,'part':part,'kendala':kendala,'catatan':catatan}));}
String today()=>DateTime.now().toString().substring(0,10);
void dlg(String title,List<Widget> isi,VoidCallback ok){showDialog(context:context,builder:(_)=>AlertDialog(title:Text(title),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:isi)),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal')),FilledButton(onPressed:(){ok();save();Navigator.pop(context);},child:const Text('Simpan'))]));}
TextField tf(TextEditingController c,String l,{bool num=false,int lines=1})=>TextField(controller:c,keyboardType:num?TextInputType.number:TextInputType.multiline,maxLines:lines,decoration:InputDecoration(labelText:l));
void tambahMesin(){final n=TextEditingController(),a=TextEditingController();dlg('Tambah Mesin',[tf(n,'Nama mesin'),tf(a,'Area')],(){if(n.text.isNotEmpty)setState(()=>mesin.add({'nama':n.text,'area':a.text}));});}
void tambahPart(){final n=TextEditingController(),k=TextEditingController(),s=TextEditingController(text:'0'),mn=TextEditingController(text:'1'),mx=TextEditingController(text:'5'),l=TextEditingController();String jenis='Sparepart Mesin';Set<String> pilih={};
showDialog(context:context,builder:(_)=>StatefulBuilder(builder:(c,setD)=>AlertDialog(title:const Text('Tambah Sparepart'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[tf(n,'Nama sparepart'),tf(k,'Tipe / kode'),
DropdownButtonFormField<String>(value:jenis,decoration:const InputDecoration(labelText:'Jenis'),items:['Sparepart Mesin','Perlengkapan Umum'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>setD(()=>jenis=v!)),
Row(children:[Expanded(child:tf(s,'Stok',num:true)),SizedBox(width:8),Expanded(child:tf(mn,'Min',num:true)),SizedBox(width:8),Expanded(child:tf(mx,'Maks',num:true))]),tf(l,'Lokasi simpan'),
if(jenis=='Sparepart Mesin')...[const SizedBox(height:10),const Text('Bisa dipakai mesin:',style:TextStyle(fontWeight:FontWeight.bold)),...mesin.map((m)=>CheckboxListTile(dense:true,title:Text(m['nama']),value:pilih.contains(m['nama']),onChanged:(v)=>setD(()=>v!?pilih.add(m['nama']):pilih.remove(m['nama']))))]])),
actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal')),FilledButton(onPressed:(){if(n.text.isEmpty)return;setState(()=>part.add({'nama':n.text,'kode':k.text,'stok':int.tryParse(s.text)??0,'min':int.tryParse(mn.text)??1,'maks':int.tryParse(mx.text)??5,'lokasi':l.text,'jenis':jenis,'mesin':jenis=='Sparepart Mesin'?pilih.toList():[],'terakhir':'-'}));save();Navigator.pop(context);},child:const Text('Simpan'))])));}
void detailPart(Map<String,dynamic> p){int stok=p['stok'],mn=p['min'],mx=p['maks']??mn*2;int butuh=(mx-stok).clamp(0,99999);
showDialog(context:context,builder:(_)=>AlertDialog(title:Text('${p['nama']} ${p['kode']}'),content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
Text('Jenis: ${p['jenis']??'Sparepart Mesin'}'),if((p['mesin'] as List).isNotEmpty)Text('Bisa dipakai: ${(p['mesin'] as List).join(', ')}'),
Text('Lokasi: ${p['lokasi']}'),Text('Terakhir diganti: ${p['terakhir']}'),const SizedBox(height:12),
Text('Stok $stok  ·  Min $mn  ·  Maks $mx',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
Text(butuh>0?'Butuh tambah $butuh':'Sudah penuh'),const SizedBox(height:8),
LinearProgressIndicator(value:mx==0?0:(stok/mx).clamp(0,1),minHeight:10,color:stok==0?Colors.red:(stok<mn?Colors.orange:Colors.green))]),
actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Tutup')),FilledButton(onPressed:(){Navigator.pop(context);pakaiPart(p);},child:const Text('Pakai / Ganti'))]));}
void pakaiPart(Map<String,dynamic> p){String? m=(p['mesin'] as List).isNotEmpty?p['mesin'][0]:null;final j=TextEditingController(text:'1'),ket=TextEditingController();
showDialog(context:context,builder:(_)=>StatefulBuilder(builder:(c,setD)=>AlertDialog(title:Text('Pakai / Ganti ${p['nama']}'),content:Column(mainAxisSize:MainAxisSize.min,children:[
if((p['mesin'] as List).isNotEmpty)DropdownButtonFormField<String>(value:m,decoration:const InputDecoration(labelText:'Mesin'),items:(p['mesin'] as List).map((e)=>DropdownMenuItem(value:e.toString(),child:Text(e.toString()))).toList(),onChanged:(v)=>setD(()=>m=v)),
tf(j,'Jumlah dipakai',num:true),tf(ket,'Kendala / tindakan')]),
actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal')),FilledButton(onPressed:(){int jumlah=int.tryParse(j.text)??1;setState((){p['stok']=(p['stok']-jumlah).clamp(0,99999);p['terakhir']=today();kendala.insert(0,{'mesin':m??p['jenis'],'judul':'Ganti ${p['nama']} x$jumlah','detail':ket.text,'tanggal':today()});});save();Navigator.pop(context);},child:const Text('Simpan'))])));}
void tambahKendala(){final m=TextEditingController(),j=TextEditingController(),d=TextEditingController(lines:3);dlg('Tambah Kendala',[tf(m,'Mesin'),tf(j,'Judul kendala'),tf(d,'Detail / tindakan',lines:3)],(){setState(()=>kendala.insert(0,{'mesin':m.text,'judul':j.text,'detail':d.text,'tanggal':today()}));});}
void tambahCatatan([Map<String,dynamic>? old]){final j=TextEditingController(text:old?['judul']??''),isi=TextEditingController(text:old?['isi']??'');String kat=old?['kategori']??'Cara Pasang';
showDialog(context:context,builder:(_)=>StatefulBuilder(builder:(c,setD)=>AlertDialog(title:Text(old==null?'Tambah Catatan':'Edit Catatan'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[tf(j,'Judul'),
DropdownButtonFormField<String>(value:kat,decoration:const InputDecoration(labelText:'Kategori'),items:['Cara Pasang','Cara Setting','Lainnya'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>setD(()=>kat=v!)),
tf(isi,'Isi catatan',lines:8)])),
actions:[if(old!=null)TextButton(onPressed:(){setState(()=>catatan.remove(old));save();Navigator.pop(context);},child:const Text('Hapus',style:TextStyle(color:Colors.red))),TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal')),FilledButton(onPressed:(){if(j.text.isEmpty)return;setState((){if(old==null){catatan.insert(0,{'judul':j.text,'kategori':kat,'isi':isi.text,'tanggal':today()});}else{old['judul']=j.text;old['kategori']=kat;old['isi']=isi.text;old['tanggal']=today();}});save();Navigator.pop(context);},child:const Text('Simpan'))])));}
@override Widget build(BuildContext c){
final habis=part.where((p)=>p['stok']==0).toList();
final menipis=part.where((p)=>p['stok']>0&&p['stok']<p['min']).toList();
Widget body;
if(tab==0){body=ListView(padding:const EdgeInsets.all(16),children:[Row(children:[Expanded(child:Card(child:Padding(padding:const EdgeInsets.all(14),child:Text('Mesin\n${mesin.length}',style:const TextStyle(fontSize:19))))),Expanded(child:Card(child:Padding(padding:const EdgeInsets.all(14),child:Text('Sparepart\n${part.length}',style:const TextStyle(fontSize:19)))))]),
Row(children:[Expanded(child:Card(color:Colors.red.shade100,child:Padding(padding:const EdgeInsets.all(14),child:Text('Habis\n${habis.length}',style:const TextStyle(fontSize:19))))),Expanded(child:Card(color:Colors.amber.shade100,child:Padding(padding:const EdgeInsets.all(14),child:Text('Menipis\n${menipis.length}',style:const TextStyle(fontSize:19)))))]),
const SizedBox(height:14),const Text('Habis',style:TextStyle(fontWeight:FontWeight.bold,fontSize:17)),
...habis.map((p)=>ListTile(leading:const Icon(Icons.error,color:Colors.red),title:Text('${p['nama']} ${p['kode']}'),subtitle:Text('Stok 0 · ${p['lokasi']}'),onTap:()=>detailPart(p))),
const Text('Menipis',style:TextStyle(fontWeight:FontWeight.bold,fontSize:17)),
...menipis.map((p)=>ListTile(leading:const Icon(Icons.warning,color:Colors.orange),title:Text('${p['nama']} ${p['kode']}'),subtitle:Text('Stok ${p['stok']} · Min ${p['min']} · Maks ${p['maks']}'),onTap:()=>detailPart(p)))]);}
else if(tab==1){body=ListView.builder(itemCount:mesin.length,itemBuilder:(_,i){final m=mesin[i];final ps=part.where((p)=>(p['mesin'] as List).contains(m['nama'])).toList();return ExpansionTile(leading:const Icon(Icons.factory),title:Text(m['nama']),subtitle:Text('${m['area']} · ${ps.length} sparepart'),children:ps.map((p)=>ListTile(title:Text('${p['nama']} ${p['kode']}'),subtitle:Text('Stok ${p['stok']}'),onTap:()=>detailPart(p))).toList());});}
else if(tab==2){final list=part.where((p)=>(filterJenis=='Semua'||p['jenis']==filterJenis)&&'${p['nama']} ${p['kode']}'.toLowerCase().contains(q.toLowerCase())).toList();
body=Column(children:[Padding(padding:const EdgeInsets.fromLTRB(12,12,12,4),child:TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Cari nama / tipe sparepart...',border:OutlineInputBorder()),onChanged:(v)=>setState(()=>q=v))),
SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['Semua','Sparepart Mesin','Perlengkapan Umum'].map((e)=>Padding(padding:const EdgeInsets.all(4),child:ChoiceChip(label:Text(e),selected:filterJenis==e,onSelected:(_)=>setState(()=>filterJenis=e)))).toList())),
Row(mainAxisAlignment:MainAxisAlignment.center,children:[ChoiceChip(label:const Text('Simple'),selected:simple,onSelected:(_)=>setState(()=>simple=true)),const SizedBox(width:8),ChoiceChip(label:const Text('Detail'),selected:!simple,onSelected:(_)=>setState(()=>simple=false))]),
Expanded(child:ListView.builder(itemCount:list.length,itemBuilder:(_,i){final p=list[i];Color col=p['stok']==0?Colors.red:(p['stok']<p['min']?Colors.orange:Colors.green);
if(simple)return ListTile(dense:true,title:Text('${p['nama']}  |  ${p['kode']}'),subtitle:(p['mesin'] as List).isNotEmpty?Text('Bisa dipakai: ${(p['mesin'] as List).join(', ')}'):Text(p['jenis']??''),trailing:Text('${p['stok']}',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold,color:col)),onTap:()=>detailPart(p));
return Card(margin:const EdgeInsets.symmetric(horizontal:12,vertical:6),child:ListTile(title:Text('${p['nama']} ${p['kode']}'),subtitle:Text('${p['jenis']}\nStok ${p['stok']} · Min ${p['min']} · Maks ${p['maks']} · Butuh tambah ${((p['maks']??0)-p['stok']).clamp(0,99999)}\n${p['lokasi']}${(p['mesin'] as List).isNotEmpty?'\nBisa dipakai: ${(p['mesin'] as List).join(', ')}':''}'),isThreeLine:true,onTap:()=>detailPart(p)));}))]);}
else if(tab==3){body=ListView.builder(itemCount:kendala.length,itemBuilder:(_,i){final k=kendala[i];return ListTile(leading:const Icon(Icons.report_problem_outlined),title:Text('${k['mesin']} - ${k['judul']}'),subtitle:Text('${k['tanggal']}\n${k['detail']}'),isThreeLine:true);});}
else{final list=catatan.where((x)=>(filterCat=='Semua'||x['kategori']==filterCat)&&'${x['judul']} ${x['isi']}'.toLowerCase().contains(qCat.toLowerCase())).toList();
body=Column(children:[Padding(padding:const EdgeInsets.fromLTRB(12,12,12,4),child:TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Cari catatan...',border:OutlineInputBorder()),onChanged:(v)=>setState(()=>qCat=v))),
SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:['Semua','Cara Pasang','Cara Setting','Lainnya'].map((e)=>Padding(padding:const EdgeInsets.all(4),child:ChoiceChip(label:Text(e),selected:filterCat==e,onSelected:(_)=>setState(()=>filterCat=e)))).toList())),
Expanded(child:ListView.builder(itemCount:list.length,itemBuilder:(_,i){final x=list[i];return Card(margin:const EdgeInsets.symmetric(horizontal:12,vertical:6),child:ListTile(title:Text(x['judul']),subtitle:Text('${x['kategori']} · ${x['tanggal']}\n${x['isi']}'),isThreeLine:true,onTap:()=>tambahCatatan(x)));}))]);}
return Scaffold(appBar:AppBar(title:const Text('Data Mesin')),body:body,
floatingActionButton:tab==1?FloatingActionButton.extended(onPressed:tambahMesin,icon:const Icon(Icons.add),label:const Text('Mesin')):tab==2?FloatingActionButton.extended(onPressed:tambahPart,icon:const Icon(Icons.add),label:const Text('Sparepart')):tab==3?FloatingActionButton.extended(onPressed:tambahKendala,icon:const Icon(Icons.add),label:const Text('Kendala')):tab==4?FloatingActionButton.extended(onPressed:()=>tambahCatatan(),icon:const Icon(Icons.add),label:const Text('Catatan')):null,
bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const[NavigationDestination(icon:Icon(Icons.dashboard),label:'Dashboard'),NavigationDestination(icon:Icon(Icons.factory),label:'Mesin'),NavigationDestination(icon:Icon(Icons.inventory),label:'Sparepart'),NavigationDestination(icon:Icon(Icons.history),label:'Kendala'),NavigationDestination(icon:Icon(Icons.note),label:'Catatan')]));
}}
