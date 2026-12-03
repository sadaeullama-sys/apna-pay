import 'package:flutter/material.dart';

void main() => runApp(const ApnaPayApp());

const red = Color(0xFFC8102E);
const dark = Color(0xFF202124);
const pale = Color(0xFFFFF1F3);

class ApnaPayApp extends StatelessWidget {
  const ApnaPayApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'APNA PAY',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF8F8F8),
      colorScheme: ColorScheme.fromSeed(seedColor: red, primary: red),
      appBarTheme: const AppBarTheme(
        backgroundColor: red, foregroundColor: Colors.white,
        centerTitle: false, elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: pale,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white, elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    home: const MainShell(),
  );
}

class DemoStore extends ChangeNotifier {
  double wallet = 12500;
  double sales = 4500;
  double expenses = 850;
  int points = 250;
  final List<String> transactions = [
    'Mobile load • Rs. 200 • Today',
    'Cash received • Rs. 1,500 • Today',
    'Utility bill • Rs. 850 • Yesterday',
  ];
  final List<String> products = ['Mobile Accessories', 'Feature Phones', 'Smart Phones', 'Mobile Repairing', 'Other'];
  void addTransaction(String title, double amount, {bool credit = false}) {
    if (credit) { wallet += amount; sales += amount; }
    else { wallet -= amount; expenses += amount; }
    transactions.insert(0, '$title • Rs. ${amount.toStringAsFixed(0)} • Just now');
    notifyListeners();
  }
}
final store = DemoStore();

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int index = 2;
  final pages = const [ContactsPage(), BusinessPage(), HomePage(), MoneyPage(), ShopPage()];
  final labels = const ['Contacts', 'Business', 'Home', 'Money', 'Shop'];
  final icons = const [Icons.contacts_outlined, Icons.storefront_outlined, Icons.home_outlined, Icons.account_balance_wallet_outlined, Icons.shopping_bag_outlined];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('APNA PAY', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
      actions: [
        IconButton(onPressed: () => _notice(context, 'Notifications', 'No new notifications in demo.'), icon: const Icon(Icons.notifications_none)),
        IconButton(onPressed: () => _notice(context, 'Statements', 'PDF statement export will be connected in the next version.'), icon: const Icon(Icons.picture_as_pdf_outlined)),
        IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MenuPage())), icon: const Icon(Icons.menu)),
      ],
    ),
    body: IndexedStack(index: index, children: pages),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (v) => setState(() => index = v),
      destinations: List.generate(5, (i) => NavigationDestination(icon: Icon(icons[i]), label: labels[i])),
    ),
    floatingActionButton: FloatingActionButton(
      backgroundColor: dark, foregroundColor: Colors.white,
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QrPage())),
      child: const Icon(Icons.qr_code_scanner),
    ),
    floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, __) => ListView(padding: const EdgeInsets.all(14), children: [
      Row(children: [const CircleAvatar(backgroundColor: pale, child: Icon(Icons.person, color: red)), const SizedBox(width: 10), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Assalam-o-Alaikum', style: TextStyle(color: Colors.black54)), Text('Welcome to APNA PAY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17))])), IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())), icon: const Icon(Icons.settings_outlined))]),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: red, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Available Wallet Balance', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 5), Text('Rs. ${store.wallet.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15), Row(children: [Expanded(child: _whiteAction(context, 'Add Money', Icons.add, const AddMoneyPage())), const SizedBox(width: 8), Expanded(child: _whiteAction(context, 'Send Money', Icons.send, const SendMoneyPage()))]),
      ])),
      const SizedBox(height: 16),
      const SectionTitle('Easyload & packages', action: 'See more'),
      Row(children: [for (final n in ['Jazz','Zong','Telenor','Ufone']) Expanded(child: _network(context,n))]),
      const SizedBox(height: 12),
      const SectionTitle('Bill payments', action: 'See more'),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 4, childAspectRatio: .9, children: const [
        ServiceTile('Electricity', Icons.bolt), ServiceTile('Gas', Icons.local_fire_department), ServiceTile('Water', Icons.water_drop), ServiceTile('Internet', Icons.wifi),
      ]),
      const SectionTitle('Business overview'),
      Row(children: [Expanded(child: StatCard('Sales', store.sales, Icons.trending_up)), const SizedBox(width: 8), Expanded(child: StatCard('Expenses', store.expenses, Icons.trending_down)), const SizedBox(width: 8), Expanded(child: StatCard('Profit', store.sales-store.expenses, Icons.account_balance))]),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Promos & special offers', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('Discover APNA PAY services and partner offers. Demo offers only.')]))
    ]),
  );
}

Widget _whiteAction(BuildContext c, String title, IconData icon, Widget page) => OutlinedButton.icon(
  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
  onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => page)),
  icon: Icon(icon), label: Text(title, style: const TextStyle(fontSize: 12)),
);
Widget _network(BuildContext c, String n) => InkWell(onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => MobilePage(network:n))), child: Column(children: [CircleAvatar(backgroundColor: pale, child: Text(n[0], style: const TextStyle(color:red,fontWeight:FontWeight.bold))), const SizedBox(height:5), Text(n, style: const TextStyle(fontSize:11))]));
class SectionTitle extends StatelessWidget { final String title; final String? action; const SectionTitle(this.title,{super.key,this.action}); @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(children:[Expanded(child:Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),if(action!=null)Text(action!,style:const TextStyle(color:red,fontSize:12))]));}
class StatCard extends StatelessWidget { final String title; final double value; final IconData icon; const StatCard(this.title,this.value,this.icon,{super.key}); @override Widget build(BuildContext c)=>Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:red),const SizedBox(height:5),Text(title,style:const TextStyle(fontSize:11,color:Colors.black54)),FittedBox(child:Text('Rs ${value.toStringAsFixed(0)}',style:const TextStyle(fontWeight:FontWeight.bold)))]));}

class ServiceTile extends StatelessWidget { final String title; final IconData icon; const ServiceTile(this.title,this.icon,{super.key}); @override Widget build(BuildContext c)=>InkWell(onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ServicePage(service:title))),child:Column(children:[CircleAvatar(backgroundColor:pale,child:Icon(icon,color:red)),const SizedBox(height:5),Text(title,textAlign:TextAlign.center,style:const TextStyle(fontSize:10))]));}

class BusinessPage extends StatelessWidget { const BusinessPage({super.key}); @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(14),children:[
  const Text('Sales & expenses',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
  const SizedBox(height:12), Row(children:[Expanded(child:StatCard('Sales',store.sales,Icons.point_of_sale)),const SizedBox(width:8),Expanded(child:StatCard('Expenses',store.expenses,Icons.money_off)),const SizedBox(width:8),Expanded(child:StatCard('Profit',store.sales-store.expenses,Icons.account_balance_wallet))]),
  const SizedBox(height:15),Row(children:[Expanded(child:FilledButton.icon(onPressed:()=>_entry(c,'Add Sale',true),icon:const Icon(Icons.add),label:const Text('Add Sale'))),const SizedBox(width:10),Expanded(child:FilledButton.tonalIcon(onPressed:()=>_entry(c,'Add Expense',false),icon:const Icon(Icons.remove),label:const Text('Expense')))]),
  const SizedBox(height:12),...['Profit & Loss','Cash Book','Transactions','Sales Report','Expense Report','Customer Ledger','Supplier Ledger','Inventory / Stock'].map((s)=>Card(child:ListTile(leading:const Icon(Icons.receipt_long,color:red),title:Text(s),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ReportPage(title:s)))))),
]);}

class ContactsPage extends StatelessWidget { const ContactsPage({super.key}); @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(14),children:[const Text('Contacts',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:12),FilledButton.icon(onPressed:()=>_notice(c,'Contacts','Contact sync requires permission and will be added separately.'),icon:const Icon(Icons.sync),label:const Text('Sync Contacts')),for(final n in ['Customer Directory','Business Contacts','Invite Friends','Saved Beneficiaries'])Card(child:ListTile(leading:const Icon(Icons.person_outline,color:red),title:Text(n),trailing:const Icon(Icons.chevron_right),onTap:()=>_notice(c,n,'Demo section.')))]);}

class MoneyPage extends StatelessWidget { const MoneyPage({super.key}); @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(14),children:[const Text('Money',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:12),Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:red,borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Wallet Balance',style:TextStyle(color:Colors.white70)),Text('Rs. ${store.wallet.toStringAsFixed(0)}',style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.bold))])),for(final item in [('Add Money',Icons.add_circle),('Send Money',Icons.send),('Request Money',Icons.call_received),('Bank Transfer',Icons.account_balance),('Raast ID',Icons.fingerprint),('Transaction History',Icons.history),('Monthly Payments',Icons.calendar_month),('Zakat Calculator',Icons.volunteer_activism)])Card(child:ListTile(leading:Icon(item.$2,color:red),title:Text(item.$1),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>item.$1=='Add Money'?const AddMoneyPage():item.$1=='Send Money'?const SendMoneyPage():ReportPage(title:item.$1)))))]);}

class ShopPage extends StatelessWidget { const ShopPage({super.key}); @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(14),children:[const Text('APNA PAY Shop',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:10),TextField(decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'Search products',filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none))),const SizedBox(height:15),Row(children:[Expanded(child:StatCard('My Points',store.points.toDouble(),Icons.stars)),const SizedBox(width:8),const Expanded(child:StatCard('My Orders',0,Icons.shopping_bag))]),const SectionTitle('Shop by categories'),GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:3,childAspectRatio:1.1,children:[for(final p in store.products)InkWell(onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ProductPage(category:p))),child:Column(children:[const CircleAvatar(radius:27,backgroundColor:pale,child:Icon(Icons.shopping_bag,color:red)),const SizedBox(height:6),Text(p,textAlign:TextAlign.center,style:const TextStyle(fontSize:11))]))]),const SectionTitle('Shop by brands'),Wrap(spacing:8,runSpacing:8,children:[for(final b in ['Samsung','Xiaomi','Oppo','Vivo','Apple','Infinix','Tecno']) Chip(label:Text(b))]),const SectionTitle('Suggested for you'),const Text('Product catalogue and checkout are demo placeholders until merchant/catalogue partners are connected.')]);}

class MenuPage extends StatelessWidget { const MenuPage({super.key}); @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Menu')),body:ListView(children:[for(final s in ['Role List','Business Card','Share & Earn','Zakat','Mahina Adaygi','Staff','Settings','About','Help','Vouchers','Schedule of Charges','FAQs'])ListTile(leading:const Icon(Icons.arrow_right,color:red),title:Text(s),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>s=='Settings'?const SettingsPage():s=='Help'?const HelpPage():ReportPage(title:s))))]));}
class SettingsPage extends StatelessWidget { const SettingsPage({super.key}); @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Settings')),body:ListView(children:[for(final s in ['Verify CNIC / KYC','Raqeeb Security','SMS Receipt','Printer Settings','Backup Data','Language','Notification Settings','Privacy & Security'])ListTile(leading:const Icon(Icons.settings,color:red),title:Text(s),onTap:()=>_notice(c,s,'Demo settings. Partner verification and device permissions are not connected.'))]));}
class HelpPage extends StatelessWidget { const HelpPage({super.key}); @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Help & Support')),body:ListView(children:[for(final s in ['Register Complaint','Track Complaint','Service Request','Feedback','FAQs','Contact Support'])ListTile(leading:const Icon(Icons.support_agent,color:red),title:Text(s),onTap:()=>_notice(c,s,'Support request demo.'))]));}

class AddMoneyPage extends StatelessWidget { const AddMoneyPage({super.key}); @override Widget build(BuildContext c)=>AmountForm(title:'Add Money',credit:true);}
class SendMoneyPage extends StatelessWidget { const SendMoneyPage({super.key}); @override Widget build(BuildContext c)=>AmountForm(title:'Send Money',credit:false);}
class AmountForm extends StatefulWidget { final String title; final bool credit; const AmountForm({super.key,required this.title,required this.credit}); @override State<AmountForm> createState()=>_AmountFormState();}
class _AmountFormState extends State<AmountForm>{final amount=TextEditingController();final phone=TextEditingController();@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(widget.title)),body:Padding(padding:const EdgeInsets.all(18),child:Column(children:[TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Mobile / Account Number',border:OutlineInputBorder())),const SizedBox(height:12),TextField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Amount (PKR)',border:OutlineInputBorder())),const SizedBox(height:18),SizedBox(width:double.infinity,child:FilledButton(onPressed:(){final v=double.tryParse(amount.text)??0;if(v<=0){_notice(c,'Invalid amount','Enter a valid amount.');return;}store.addTransaction(widget.title,v,credit:widget.credit);Navigator.pop(c);_notice(c,'Demo complete','This is a local demo only. No real money moved.');},child:Text(widget.title)))])));}
class MobilePage extends StatelessWidget { final String network; const MobilePage({super.key,required this.network}); @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text('$network Load & Packages')),body:ListView(children:[for(final s in ['Rs. 100 Load','Rs. 200 Load','Weekly Package','Monthly Package','Internet Bundle','Call & SMS Bundle'])Card(child:ListTile(title:Text(s),subtitle:const Text('Demo package • provider API not connected'),trailing:const Icon(Icons.chevron_right),onTap:()=>_notice(c,s,'Real purchase requires an authorized network API.')))]));}
class ServicePage extends StatelessWidget { final String service; const ServicePage({super.key,required this.service}); @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text('$service Payment')),body:Padding(padding:const EdgeInsets.all(18),child:Column(children:[TextField(decoration:InputDecoration(labelText:'$service reference / consumer number',border:const OutlineInputBorder())),const SizedBox(height:12),TextField(keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Amount (PKR)',border:OutlineInputBorder())),const SizedBox(height:18),SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>_notice(c,'Demo Payment','No bill was paid. Live biller API is not connected.'),child:const Text('Continue')))])));}
class QrPage extends StatelessWidget { const QrPage({super.key}); @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Scan QR')),body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.qr_code_2,size:120,color:red),const Text('APNA PAY QR Demo',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),const SizedBox(height:10),const Text('Camera scanner and merchant QR payments are not connected.'),const SizedBox(height:16),FilledButton(onPressed:()=>_notice(c,'QR','QR scan requires camera and payment partner integration.'),child:const Text('Start Scan'))])));}
class ReportPage extends StatelessWidget { final String title; const ReportPage({super.key,required this.title}); @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(title)),body:AnimatedBuilder(animation:store,builder:(_,__)=>ListView(padding:const EdgeInsets.all(16),children:[Text(title,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:12),StatCard('Sales',store.sales,Icons.trending_up),const SizedBox(height:8),StatCard('Expenses',store.expenses,Icons.trending_down),const SizedBox(height:8),StatCard('Profit',store.sales-store.expenses,Icons.account_balance),const SectionTitle('Recent entries'),for(final t in store.transactions)ListTile(leading:const Icon(Icons.receipt,color:red),title:Text(t))])));}
class ProductPage extends StatelessWidget { final String category; const ProductPage({super.key,required this.category}); @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(category)),body:Center(child:Text('$category catalogue demo')));}
class ZakatPage extends StatelessWidget { const ZakatPage({super.key}); @override Widget build(BuildContext c)=>const SizedBox();}
void _entry(BuildContext c,String title,bool credit){final amount=TextEditingController();showDialog(context:c,builder:(d)=>AlertDialog(title:Text(title),content:TextField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Amount PKR')),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Cancel')),FilledButton(onPressed:(){final v=double.tryParse(amount.text)??0;if(v>0)store.addTransaction(title,v,credit:credit);Navigator.pop(d);},child:const Text('Save'))]));}
void _notice(BuildContext c,String title,String message)=>showDialog(context:c,builder:(d)=>AlertDialog(title:Text(title),content:Text(message),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('OK'))]));
