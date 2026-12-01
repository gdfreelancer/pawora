import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../../../core/widgets/app_record_actions.dart';
import '../../pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../../health/presentation/health_ui.dart';
import '../data/owner_additional_store.dart';
import '../domain/owner_additional_models.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/app_tab_selector.dart';\nimport '../../../../core/presentation/status_settings_screen.dart';

class OwnerAdditionalScreen extends StatefulWidget {
  const OwnerAdditionalScreen({super.key});
  @override State<OwnerAdditionalScreen> createState()=>_OwnerAdditionalScreenState();
}
class _OwnerAdditionalScreenState extends State<OwnerAdditionalScreen> {
  int tab=0;
  static const products=[
    ShopProduct(id:'food-dog',name:'Everyday nutrition food',category:'Food',description:'Balanced everyday food option. Check the label and choose a formula appropriate for your pet’s life stage.',price:18.50,species:'Dog'),
    ShopProduct(id:'food-cat',name:'Complete cat food',category:'Food',description:'Complete food option for adult cats. Review ingredients and feeding guidance before use.',price:16.00,species:'Cat'),
    ShopProduct(id:'horse-brush',name:'Soft grooming brush',category:'Grooming',description:'A soft brush for routine coat care. Choose a brush suitable for your horse’s coat.',price:12.00,species:'Horse'),
    ShopProduct(id:'toy-dog',name:'Enrichment toy',category:'Toys',description:'Supervised play toy to support enrichment. Inspect regularly for wear or damage.',price:9.50,species:'Dog, Cat'),
    ShopProduct(id:'bowl',name:'Stainless feeding bowl',category:'Accessories',description:'Easy-clean feeding bowl. Select a size suitable for your pet.',price:7.25,species:'All pets'),
    ShopProduct(id:'lead',name:'Everyday walking lead',category:'Accessories',description:'Walking accessory. Check fit, strength and condition before every use.',price:11.00,species:'Dog'),
  ];
  static const guides=[
    ('Puppy basics','Training','Build short, positive sessions around name response, calm handling and rewards.','Dog'),
    ('Loose-leash walking','Walking','Reward your dog for checking in and walking beside you. Increase distractions gradually.','Dog'),
    ('Litter-box routine','Home habits','Keep the litter area clean, quiet and easy to reach. Reward calm routine; avoid punishment.','Cat'),
    ('Carrier confidence','Handling','Leave the carrier open with familiar bedding and treats. Let your cat explore at its own pace.','Cat'),
    ('Ground manners','Horse care','Practise calm leading and personal-space cues with an experienced handler in a safe area.','Horse'),
    ('Coat and hoof handling','Horse care','Introduce touch gradually and use an experienced handler or farrier for hoof care.','Horse'),
    ('Calm socialisation','Behaviour','Use gradual, positive introductions and allow your pet to retreat when uncomfortable.','All pets'),
    ('Enrichment at home','Enrichment','Rotate safe toys, scent games and age-appropriate activities with supervision.','All pets'),
  ];
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:OwnerAdditionalStore.instance,builder:(context,_){
    final store=OwnerAdditionalStore.instance;
    return Scaffold(appBar:AppBar(title:const Text('More care tools')),body:ListView(padding:const EdgeInsets.all(AppSpacing.lg),children:[
      const Text('Helpful tools for everyday life with your pet.',style:TextStyle(color:AppColors.textMuted)),
      const SizedBox(height:AppSpacing.md),
      AppTabSelector(
         items: const [
           AppTabItem(label: 'Reminders', icon: LucideIcons.bell),
           AppTabItem(label: 'Training', icon: LucideIcons.graduationCap),
           AppTabItem(label: 'Shop', icon: LucideIcons.shoppingBag),
           AppTabItem(label: 'Emergency', icon: LucideIcons.heartPulse),
           AppTabItem(label: 'Profile', icon: LucideIcons.userRound),\n           AppTabItem(label: 'Settings', icon: LucideIcons.settings),
         ],
         selectedIndex: tab,
         onChanged: (index) => setState(() => tab = index),
       ),
      const SizedBox(height:AppSpacing.md),
      if(tab==0)_reminders(context,store) else if(tab==1)_training(context,store) else if(tab==2)_shop(context,store) else if(tab==3)_emergency(context,store) else if(tab==4)_profile() else _settings(context),
    ]));
  });

  Widget _settings(BuildContext context) => Column(crossAxisAlignment:CrossAxisAlignment.start,children:[\n    Text('Settings',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),\n    const SizedBox(height:AppSpacing.md),\n    PaworaCard(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(LucideIcons.listChecks,color:AppColors.primary),title:const Text('Appointment & treatment statuses',style:TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)),subtitle:const Text('Add, edit or remove status options',style:TextStyle(color:AppColors.textMuted,fontSize:12)),trailing:const Icon(LucideIcons.chevronRight),onTap:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const StatusSettingsScreen())))),\n  ]);\n\n  Widget _profile() => Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('Your profile',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
    const SizedBox(height:AppSpacing.md),
    const PaworaCard(child:Row(children:[
      CircleAvatar(radius:27,backgroundColor:AppColors.primarySoft,child:Icon(LucideIcons.userRound,color:AppColors.primary)),
      SizedBox(width:AppSpacing.md),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Pet Parent',style:TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),
        SizedBox(height:3),
        Text('Your owner profile settings will be available here.',style:TextStyle(color:AppColors.textMuted,fontSize:12)),
      ])),
    ])),
    const SizedBox(height:AppSpacing.md),
    const PaworaCard(child:Text('Your selected app role is fixed for this installation.',style:TextStyle(color:AppColors.textMuted))),
  ]);

  Widget _reminders(BuildContext c,OwnerAdditionalStore s){
    final pets=PetStore.instance.pets;
    final entries=[...s.reminders]..sort((a,b)=>a.dueAt.compareTo(b.dueAt));
    final pending=entries.where((e)=>!e.completed).toList();
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('Care reminders',style:_heading),Text(pending.length.toString()+' pending',style:const TextStyle(color:AppColors.textMuted,fontSize:12))]),
      const SizedBox(height:8),
      if(pets.isEmpty)const _InfoCard('Add a pet first','Create a pet profile to set up personalised reminders.'),
      if(pets.isNotEmpty)SizedBox(width:double.infinity,child:ElevatedButton.icon(onPressed:()=>_showForm(c,_ReminderForm(pets:pets)),icon:const Icon(LucideIcons.plus,size:18),label:const Text('Add reminder'))),
      const SizedBox(height:8),
      if(entries.isEmpty&&pets.isNotEmpty)const _InfoCard('No reminders yet','Add reminders for meals, medication, vaccines, grooming or appointments.'),
      ...entries.map((e){final pet=pets.where((p)=>p.id==e.petId);final petName=pet.isEmpty?'Pet':pet.first.name;final overdue=!e.completed&&e.dueAt.isBefore(DateTime.now());return Padding(padding:const EdgeInsets.only(bottom:8),child:PaworaCard(child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Checkbox(value:e.completed,onChanged:(_)=>s.toggleReminder(e.id),activeColor:AppColors.primary),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(e.title,style:TextStyle(fontWeight:FontWeight.w900,color:AppColors.text,decoration:e.completed?TextDecoration.lineThrough:null)),
          Text(petName+' • '+e.category,style:const TextStyle(color:AppColors.textMuted,fontSize:12)),
          const SizedBox(height:4),Text(_dateTime(e.dueAt)+' • '+e.repeat,style:const TextStyle(fontSize:12,color:AppColors.text)),
          if(e.notes.isNotEmpty)Text(e.notes,style:const TextStyle(fontSize:12,color:AppColors.textMuted)),
          if(overdue)const Text('Overdue',style:TextStyle(color:AppColors.error,fontWeight:FontWeight.w800,fontSize:11)),
        ])),
        AppRecordActions(onEdit:()=>_showForm(c,_ReminderForm(pets:pets,existing:e),existing:e),onDelete:()=>s.removeReminder(e.id)),
      ])));}),
      const SizedBox(height:8),const Text('These are in-app checklist reminders only. Scheduled notifications will require a later notification integration.',style:TextStyle(fontSize:12,color:AppColors.textMuted)),
    ]);
  }

  Widget _training(BuildContext c,OwnerAdditionalStore s){
    final pets=PetStore.instance.pets;
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Positive training guides',style:_heading),
      const SizedBox(height:5),const Text('Short, reward-based ideas. Adapt each activity to your pet’s age, health and comfort.',style:TextStyle(fontSize:12,color:AppColors.textMuted)),
      const SizedBox(height:AppSpacing.md),
      if(pets.isEmpty)const _InfoCard('Add a pet first','Training progress is linked to a pet profile.'),
      ...guides.map((g){
        final applicable=pets.where((p)=>g.$4=='All pets'||p.species.label==g.$4).toList();
        final guidePet=applicable.isEmpty?null:applicable.first;
        final progress=guidePet==null?null:s.training.where((x)=>x.petId==guidePet.id&&x.topic==g.$1).firstOrNull;
        final count=progress?.completedSteps??0;
        return Padding(padding:const EdgeInsets.only(bottom:9),child:PaworaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Expanded(child:Text(g.$1,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text))),Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),decoration:BoxDecoration(color:AppColors.primarySoft,borderRadius:BorderRadius.circular(20)),child:Text(g.$2,style:const TextStyle(fontSize:10,color:AppColors.text,fontWeight:FontWeight.w800)))]),
          const SizedBox(height:6),Text(g.$3,style:const TextStyle(fontSize:12,color:AppColors.textMuted,height:1.4)),
          if(guidePet!=null)...[
            const SizedBox(height:10),Row(children:[Expanded(child:Text(guidePet.name+' • '+count.toString()+'/5 practice sessions',style:const TextStyle(fontSize:11,color:AppColors.textMuted))),Wrap(spacing:2,children:[IconButton(tooltip:'Decrease progress',onPressed:progress==null||count==0?null:()=>s.saveTraining(TrainingProgress(id:progress.id,petId:guidePet.id,topic:g.$1,completedSteps:count-1,notes:progress.notes)),icon:const Icon(LucideIcons.minus,size:18)),TextButton(onPressed:()=>s.saveTraining(TrainingProgress(id:progress?.id??guidePet.id+g.$1,petId:guidePet.id,topic:g.$1,completedSteps:(count+1).clamp(0,5).toInt(),notes:progress?.notes??'')),child:Text(count>=5?'Completed':'Log session')),if(progress!=null)AppRecordActions(onDelete:()=>s.removeTraining(guidePet.id,g.$1))])]),
            LinearProgressIndicator(value:count/5,minHeight:5,backgroundColor:AppColors.surfaceSoft,color:AppColors.secondary,borderRadius:BorderRadius.circular(10)),
          ],
        ])));
      }),
      const SizedBox(height:8),const Text('Training is educational and not a substitute for a qualified trainer or veterinary behaviour professional, especially for fear, aggression or pain-related behaviour.',style:TextStyle(fontSize:12,color:AppColors.textMuted)),
    ]);
  }

  Widget _shop(BuildContext c,OwnerAdditionalStore s){
    final categories=products.map((p)=>p.category).toSet().toList();
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('Pet shop',style:_heading),Text(s.cart.length.toString()+' saved in cart',style:const TextStyle(fontSize:11,color:AppColors.textMuted))]),
      const SizedBox(height:5),const Text('A sample local catalogue for browsing and wishlists. No checkout or live inventory.',style:TextStyle(fontSize:12,color:AppColors.textMuted)),
      const SizedBox(height:AppSpacing.md),
      ...categories.map((category)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(category,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),const SizedBox(height:8),
        ...products.where((p)=>p.category==category).map((p)=>Padding(padding:const EdgeInsets.only(bottom:8),child:PaworaCard(child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Container(width:44,height:44,decoration:const BoxDecoration(color:AppColors.primarySoft,shape:BoxShape.circle),child:Icon(_productIcon(p.category),color:AppColors.primary)),
          const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(p.name,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),
            Text(p.species+' • '+p.category,style:const TextStyle(fontSize:11,color:AppColors.textMuted)),
            const SizedBox(height:4),Text(p.description,style:const TextStyle(fontSize:12,color:AppColors.textMuted,height:1.35)),
            const SizedBox(height:5),Text('\$'+p.price.toStringAsFixed(2),style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),
            Row(children:[TextButton.icon(onPressed:()=>s.toggleWishlist(p.id),icon:Icon(s.wishlist.contains(p.id)?LucideIcons.heart:LucideIcons.heartPlus,size:16),label:Text(s.wishlist.contains(p.id)?'Saved':'Wishlist')),TextButton.icon(onPressed:()=>s.toggleCart(p.id),icon:Icon(s.cart.contains(p.id)?LucideIcons.check:LucideIcons.shoppingCart,size:16),label:Text(s.cart.contains(p.id)?'Added':'Add to cart'))]),
          ])),
        ])))),
        const SizedBox(height:8),
      ])),
      const Text('Prices and products are illustrative sample data, not live offers. No purchase, payment, shipping or stock reservation is performed.',style:TextStyle(fontSize:12,color:AppColors.textMuted)),
    ]);
  }

  Widget _emergency(BuildContext c,OwnerAdditionalStore s){
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Emergency information',style:_heading),
      const SizedBox(height:6),const _InfoCard('If your pet may be in immediate danger','Contact a veterinarian or emergency animal hospital now. Keep your pet calm and transport them safely. Do not delay professional care to use an app guide.'),
      const SizedBox(height:AppSpacing.md),
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('Your emergency contacts',style:TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),TextButton.icon(onPressed:()=>_showForm(c,const _ContactForm()),icon:const Icon(LucideIcons.plus,size:16),label:const Text('Add'))]),
      if(s.contacts.isEmpty)const _InfoCard('No contacts saved','Add your veterinarian, nearest emergency clinic and a trusted emergency contact.'),
      ...s.contacts.map((e)=>Padding(padding:const EdgeInsets.only(bottom:8),child:PaworaCard(child:Row(children:[
        const CircleAvatar(backgroundColor:AppColors.primarySoft,child:Icon(LucideIcons.phone,color:AppColors.primary)),
        const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e.name,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),Text(e.type+' • '+e.phone,style:const TextStyle(fontSize:12,color:AppColors.textMuted)),if(e.address.isNotEmpty)Text(e.address,style:const TextStyle(fontSize:12,color:AppColors.textMuted)),if(e.notes.isNotEmpty)Text(e.notes,style:const TextStyle(fontSize:12,color:AppColors.textMuted))])),
        AppRecordActions(onEdit:()=>_showForm(c,_ContactForm(existing:e),existing:e),onDelete:()=>s.removeContact(e.id)),
      ])))),
      const SizedBox(height:AppSpacing.md),const Text('First-aid quick guidance',style:TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),
      const SizedBox(height:8),
      const _FirstAid('Bleeding','Apply gentle, steady pressure with clean gauze or cloth while arranging urgent veterinary care. Do not remove deeply embedded objects.'),
      const _FirstAid('Possible poisoning','Move the pet away from the substance, keep the packaging if safe, and call a veterinarian or animal poison service immediately. Do not induce vomiting unless instructed.'),
      const _FirstAid('Heat stress','Move to a cool, shaded place and contact a veterinarian urgently. Begin gentle cooling with cool—not ice-cold—water while arranging transport.'),
      const _FirstAid('Seizure','Clear nearby hazards, time the episode and keep hands away from the mouth. Seek urgent veterinary advice, especially for a first, prolonged or repeated seizure.'),
      const _FirstAid('Choking or breathing difficulty','Treat as an emergency and seek immediate veterinary help. Avoid blind finger sweeps inside the mouth.'),
      const SizedBox(height:8),const Text('This general information cannot diagnose or treat an emergency. Species-specific first aid and urgent veterinary assessment are essential.',style:TextStyle(fontSize:12,color:AppColors.textMuted)),
    ]);
  }

  Future<void> _showForm(BuildContext c,Widget form,{Object? existing})async{
    final value=await showModalBottomSheet<Object>(context:c,isScrollControlled:true,useSafeArea:true,showDragHandle:true,backgroundColor:AppColors.surface,builder:(_)=>form);
    if(value is CareReminder){if(existing==null)OwnerAdditionalStore.instance.addReminder(value);else OwnerAdditionalStore.instance.updateReminder(value);}
    if(value is EmergencyContact){if(existing==null)OwnerAdditionalStore.instance.addContact(value);else OwnerAdditionalStore.instance.updateContact(value);}
  }
  TextStyle get _heading=>const TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:AppColors.text);
  IconData _productIcon(String category)=>category=='Food'?LucideIcons.bone:category=='Grooming'?LucideIcons.sparkles:category=='Toys'?LucideIcons.package:LucideIcons.shoppingBag;
  String _dateTime(DateTime d)=>d.day.toString().padLeft(2,'0')+'/'+d.month.toString().padLeft(2,'0')+'/'+d.year.toString()+' • '+d.hour.toString().padLeft(2,'0')+':'+d.minute.toString().padLeft(2,'0');
}

class _InfoCard extends StatelessWidget{
 const _InfoCard(this.title,this.body);final String title,body;
 @override Widget build(BuildContext c)=>PaworaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),const SizedBox(height:5),Text(body,style:const TextStyle(fontSize:12,color:AppColors.textMuted,height:1.4))]));
}
class _FirstAid extends StatelessWidget{
 const _FirstAid(this.title,this.body);final String title,body;
 @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.only(bottom:8),child:PaworaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),const SizedBox(height:4),Text(body,style:const TextStyle(fontSize:12,color:AppColors.textMuted,height:1.4))])));
}
class _ReminderForm extends StatefulWidget{
 const _ReminderForm({required this.pets,this.existing});final List<Pet> pets;final CareReminder? existing;
 @override State<_ReminderForm> createState()=>_ReminderFormState();
}
class _ReminderFormState extends State<_ReminderForm>{
 final keyForm=GlobalKey<FormState>();late String petId,category,repeat;final title=TextEditingController(),notes=TextEditingController();DateTime due=DateTime.now().add(const Duration(hours:1));
 static const categories=['Feeding','Medication','Vaccination','Deworming','Appointment','Grooming','Exercise','Dental care','Other'];
 static const repeats=['Does not repeat','Daily','Weekly','Monthly','Yearly'];
 @override void initState(){super.initState();final e=widget.existing;petId=e?.petId??widget.pets.first.id;category=e?.category??categories.first;repeat=e?.repeat??repeats.first;due=e?.dueAt??due;title.text=e?.title??'';notes.text=e?.notes??'';}
 @override void dispose(){title.dispose();notes.dispose();super.dispose();}
 Future<void> pick()async{final d=await showDatePicker(context:context,initialDate:due,firstDate:DateTime.now().subtract(const Duration(days:365)),lastDate:DateTime.now().add(const Duration(days:3650)));if(d==null||!mounted)return;final t=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(due));if(t!=null)setState(()=>due=DateTime(d.year,d.month,d.day,t.hour,t.minute));}
 void save(){if(!keyForm.currentState!.validate())return;Navigator.pop(context,CareReminder(id:widget.existing?.id??DateTime.now().microsecondsSinceEpoch.toString(),petId:petId,title:title.text.trim(),category:category,dueAt:due,repeat:repeat,notes:notes.text.trim(),completed:widget.existing?.completed??false));}
 @override Widget build(BuildContext c)=>_FormSheet(title:widget.existing==null?'New reminder':'Edit reminder',child:Form(key:keyForm,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
  _label('Pet'),AppSelectField<String>(label:'Pet',value:petId,items:widget.pets.map((p)=>p.id).toList(),itemLabel:(id)=>widget.pets.firstWhere((p)=>p.id==id).name,onChanged:(v)=>setState(()=>petId=v)),
  const SizedBox(height:9),_label('Reminder'),TextFormField(controller:title,validator:(v)=>v==null||v.trim().isEmpty?'Enter a reminder':null,decoration:const InputDecoration(hintText:'e.g. Evening medicine')),
  const SizedBox(height:9),_label('Category'),AppSelectField<String>(label:'Category',value:category,items:categories,itemLabel:(v)=>v,onChanged:(v)=>setState(()=>category=v)),
  const SizedBox(height:9),_label('Due date and time'),OutlinedButton.icon(onPressed:pick,icon:const Icon(LucideIcons.calendarClock,size:17),label:Text(due.toString().substring(0,16))),
  const SizedBox(height:9),_label('Repeat'),AppSelectField<String>(label:'Repeat',value:repeat,items:repeats,itemLabel:(v)=>v,onChanged:(v)=>setState(()=>repeat=v)),
  const SizedBox(height:9),_label('Notes'),TextFormField(controller:notes,maxLines:2,decoration:const InputDecoration(hintText:'Optional details')),
  const SizedBox(height:AppSpacing.md),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:save,child:Text(widget.existing==null?'Save reminder':'Save changes'))),
 ])));
}
class _ContactForm extends StatefulWidget{const _ContactForm({this.existing});final EmergencyContact? existing;@override State<_ContactForm> createState()=>_ContactFormState();}
class _ContactFormState extends State<_ContactForm>{
 final keyForm=GlobalKey<FormState>();final name=TextEditingController(),phone=TextEditingController(),address=TextEditingController(),notes=TextEditingController();String type='Veterinarian';
 @override void initState(){super.initState();final e=widget.existing;name.text=e?.name??'';phone.text=e?.phone??'';address.text=e?.address??'';notes.text=e?.notes??'';type=e?.type??'Veterinarian';}
 @override void dispose(){name.dispose();phone.dispose();address.dispose();notes.dispose();super.dispose();}
 void save(){if(!keyForm.currentState!.validate())return;Navigator.pop(context,EmergencyContact(id:widget.existing?.id??DateTime.now().microsecondsSinceEpoch.toString(),name:name.text.trim(),phone:phone.text.trim(),type:type,address:address.text.trim(),notes:notes.text.trim()));}
 @override Widget build(BuildContext c)=>_FormSheet(title:widget.existing==null?'Add emergency contact':'Edit emergency contact',child:Form(key:keyForm,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
  _label('Contact name'),TextFormField(controller:name,validator:(v)=>v==null||v.trim().isEmpty?'Enter a name':null,decoration:const InputDecoration(hintText:'Clinic or contact name')),
  const SizedBox(height:9),_label('Phone'),TextFormField(controller:phone,keyboardType:TextInputType.phone,validator:(v)=>v==null||v.trim().isEmpty?'Enter a phone number':null,decoration:const InputDecoration(hintText:'Phone number')),
  const SizedBox(height:9),_label('Type'),AppSelectField<String>(label:'Contact type',value:type,items:const ['Veterinarian','Emergency clinic','Pet hospital','Trusted contact','Other'],itemLabel:(v)=>v,onChanged:(v)=>setState(()=>type=v)),
  const SizedBox(height:9),_label('Address'),TextFormField(controller:address,decoration:const InputDecoration(hintText:'Optional address')),
  const SizedBox(height:9),_label('Notes'),TextFormField(controller:notes,maxLines:2,decoration:const InputDecoration(hintText:'Opening hours or other details')),
  const SizedBox(height:AppSpacing.md),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:save,child:Text(widget.existing==null?'Save contact':'Save changes'))),
 ])));
}
class _FormSheet extends StatelessWidget{
 const _FormSheet({required this.title,required this.child});final String title;final Widget child;
 @override Widget build(BuildContext c)=>Padding(padding:EdgeInsets.fromLTRB(AppSpacing.lg,AppSpacing.sm,AppSpacing.lg,MediaQuery.viewInsetsOf(c).bottom+AppSpacing.lg),child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text(title,style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(height:AppSpacing.md),child])));
}
Widget _label(String text)=>Padding(padding:const EdgeInsets.only(bottom:5),child:Text(text,style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)));
