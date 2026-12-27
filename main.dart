
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main()=>runApp(const MyApp());
class MyApp extends StatelessWidget{const MyApp({super.key});@override Widget build(BuildContext c)=>MaterialApp(debugShowCheckedModeBanner:false,title:'Data Mesin',theme:ThemeData(colorSchemeSeed:Colors.blue,useMaterial3:true),home:const Home());}

class Home extends StatefulWidget{const Home({super.key});@override State<Home> createState()=>_HomeState();}
class _HomeState extends State<Home>{
 int tab=0; String q='';
 List<Map<String,dynamic>> mesin=[
  {'nama':'TCF 1','area':'Panel Room'},{'nama':'TCF 2','area':'Panel Room'},{'nama':'TCF 3','area':'Panel Room'},{'nama':'Mesin Sera 1','area':'Produksi'}];
 List<Map<String,dynamic>> part=[
  {'nama':'Bearing 6205','kode':'6205','stok':10,'min':3,'lokasi':'Rak A1','mesin':['TCF 1','TCF 2','TCF 3'],'terakhir':'2026-11-10'},
  {'nama':'Kabel PROFIBUS','kode':'6XV1830','stok':2,'min':2,'lokasi':'Rak B2','mesin':['TCF 1','TCF 2','TCF 3'],'terakhir':'2026-10-01'},
  {'nama':'Pisau Cutter','kode':'CUT-01','stok':5,'min':2,'lokasi':'Rak C1','mesin':['Mesin Sera 1'],'terakhir':'2026-12-01'}];
 List<Map<String,dynamic>> kendala=[
  {'mesin':'TCF 2','judul':'Alarm PROFIBUS','detail':'Muncul saat suhu panel naik','tanggal':'2026-12-20'}];

 @override void initState(){super.initState();load();}
 Future<void> load() async{final p=await SharedPreferences.getInstance();final s=p.getString('data');if(s!=null){final d=jsonDecode(s);setState((){mesin=List<Map<String,dynamic>>.from(d['mesin']);part=List<Map<String,dynamic>>.from(d['part']);kendala=List<Map<String,dynamic>>.from(d['kendala']);});}}
 Future<void> save() async{final p=await SharedPreferences.getInstance();await p.setString('data',jsonEncode({'mesin':mesin,'part':part,'kendala':kendala}));}

 void dialogTambahMesin(){final n=TextEditingController(),a=TextEditingController();showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('Tambah Mesin'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'Nama mesin')),TextField(controller:a,decoration:const InputDecoration(labelText:'Area'))]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal')),FilledButton(onPressed:(){if(n.text.isEmpty)return;setState(()=>mesin.add({'nama':n.text,'area':a.text}));save();Navigator.pop(context);},child:const Text('Simpan'))]));}

 void dialogTambahPart(){final n=TextEditingController(),k=TextEditingController(),s=TextEditingController(text:'0'),mn=TextEditingController(text:'1'),l=TextEditingController();Set<String> pilih={};
  showDialog(context:context,builder:(_)=>StatefulBuilder(builder:(c,setD)=>AlertDialog(title:const Text('Tambah Sparepart'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
   TextField(controller:n,decoration:const InputDecoration(labelText:'Nama part')),TextField(controller:k,decoration:const InputDecoration(labelText:'Kode part')),
   Row(children:[Expanded(child:TextField(controller:s,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Stok gabungan'))),const SizedBox(width:8),Expanded(child:TextField(controller:mn,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Stok minimum')))]),
   TextField(controller:l,decoration:const InputDecoration(labelText:'Lokasi simpan')),const SizedBox(height:12),const Text('Dipakai mesin:',style:TextStyle(fontWeight:FontWeight.bold)),
   ...mesin.map((m)=>CheckboxListTile(dense:true,title:Text(m['nama']),value:pilih.contains(m['nama']),onChanged:(v)=>setD(()=>v! ? pilih.add(m['nama']) : pilih.remove(m['nama']))))
  ])),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal')),FilledButton(onPressed:(){if(n.text.isEmpty)return;setState(()=>part.add({'nama':n.text,'kode':k.text,'stok':int.tryParse(s.text)??0,'min':int.tryParse(mn.text)??1,'lokasi':l.text,'mesin':pilih.toList(),'terakhir':'-'}));save();Navigator.pop(context);},child:const Text('Simpan'))])));}

 void pakaiPart(Map<String,dynamic> p){String? m=(p['mesin'] as List).isNotEmpty?p['mesin'][0]:null;final j=TextEditingController(text:'1'),ket=TextEditingController();
  showDialog(context:context,builder:(_)=>StatefulBuilder(builder:(c,setD)=>AlertDialog(title:Text('Pakai / Ganti ${p['nama']}'),content:Column(mainAxisSize:MainAxisSize.min,children:[
   DropdownButtonFormField<String>(value:m,decoration:const InputDecoration(labelText:'Mesin'),items:(p['mesin'] as List).map((e)=>DropdownMenuItem(value:e.toString(),child:Text(e.toString()))).toList(),onChanged:(v)=>setD(()=>m=v)),
   TextField(controller:j,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Jumlah dipakai')),
   TextField(controller:ket,decoration:const InputDecoration(labelText:'Kendala / tindakan'))]),
   actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Batal')),FilledButton(onPressed:(){int jumlah=int.tryParse(j.text)??1;setState((){p['stok']=(p['stok']-jumlah).clamp(0,99999);p['terakhir']=DateTime.now().toString().substring(0,10);kendala.insert(0,{'mesin':m??'-','judul':'Ganti ${p['nama']} x$jumlah','detail':ket.text,'tanggal':p['terakhir']});});save();Navigator.pop(context);},child:const Text('Simpan'))])));}

 @override Widget build(BuildContext c){
  final menipis=part.where((p)=>p['stok']<=p['min']).length;
  Widget body;
  if(tab==0){body=ListView(padding:const EdgeInsets.all(16),children:[Text('Data Data Mesin',style:Theme.of(c).textTheme.headlineSmall),const SizedBox(height:16),
   Row(children:[Expanded(child:Card(child:Padding(padding:const EdgeInsets.all(16),child:Text('Mesin\n${mesin.length}',style:const TextStyle(fontSize:20))))),Expanded(child:Card(child:Padding(padding:const EdgeInsets.all(16),child:Text('Sparepart\n${part.length}',style:const TextStyle(fontSize:20))))),Expanded(child:Card(color:menipis>0?Colors.amber.shade100:null,child:Padding(padding:const EdgeInsets.all(16),child:Text('Menipis\n$menipis',style:const TextStyle(fontSize:20)))))]),
   const SizedBox(height:16),const Text('Stok menipis',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
   ...part.where((p)=>p['stok']<=p['min']).map((p)=>ListTile(leading:const Icon(Icons.warning,color:Colors.orange),title:Text(p['nama']),subtitle:Text('Stok gabungan: ${p['stok']} • ${(p['mesin'] as List).join(', ')}')))]);}
  else if(tab==1){body=ListView.builder(itemCount:mesin.length,itemBuilder:(_,i){final m=mesin[i];final parts=part.where((p)=>(p['mesin'] as List).contains(m['nama'])).toList();return ExpansionTile(leading:const Icon(Icons.precision_manufacturing),title:Text(m['nama']),subtitle:Text('${m['area']} • ${parts.length} sparepart'),children:parts.map((p)=>ListTile(title:Text(p['nama']),subtitle:Text('${p['kode']} • Stok gabungan ${p['stok']}'))).toList());});}
  else if(tab==2){final list=part.where((p)=>'${p['nama']} ${p['kode']}'.toLowerCase().contains(q.toLowerCase())).toList();
   body=Column(children:[Padding(padding:const EdgeInsets.all(12),child:TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Cari part / kode',border:OutlineInputBorder()),onChanged:(v)=>setState(()=>q=v))),
   Expanded(child:ListView.builder(itemCount:list.length,itemBuilder:(_,i){final p=list[i];return Card(margin:const EdgeInsets.symmetric(horizontal:12,vertical:6),child:ListTile(title:Text(p['nama']),subtitle:Text('Kode: ${p['kode']}\nStok gabungan: ${p['stok']} (min ${p['min']}) • ${p['lokasi']}\nMesin: ${(p['mesin'] as List).join(', ')}\nTerakhir diganti: ${p['terakhir']}'),isThreeLine:true,trailing:IconButton(icon:const Icon(Icons.build),tooltip:'Pakai/Ganti',onPressed:()=>pakaiPart(p))));}))]);}
  else{body=ListView.builder(itemCount:kendala.length,itemBuilder:(_,i){final k=kendala[i];return ListTile(leading:const Icon(Icons.report_problem_outlined),title:Text('${k['mesin']} - ${k['judul']}'),subtitle:Text('${k['tanggal']}\n${k['detail']}'),isThreeLine:true);});}

  return Scaffold(appBar:AppBar(title:const Text('Data Mesin')),body:body,
   floatingActionButton: tab==1?FloatingActionButton.extended(onPressed:dialogTambahMesin,icon:const Icon(Icons.add),label:const Text('Mesin')):tab==2?FloatingActionButton.extended(onPressed:dialogTambahPart,icon:const Icon(Icons.add),label:const Text('Sparepart')):null,
   bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const[NavigationDestination(icon:Icon(Icons.dashboard),label:'Dashboard'),NavigationDestination(icon:Icon(Icons.factory),label:'Mesin'),NavigationDestination(icon:Icon(Icons.inventory),label:'Sparepart'),NavigationDestination(icon:Icon(Icons.history),label:'Kendala')]));
 }
}
