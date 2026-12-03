import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../../../core/widgets/app_record_actions.dart';
import '../../pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../../health/presentation/health_ui.dart';
import '../domain/daily_care_models.dart';
import '../data/daily_care_store.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/app_date_field.dart';

class DailyCareScreen extends StatefulWidget {
 const DailyCareScreen({super.key});
 @override State<DailyCareScreen> createState()=>_DailyCareScreenState();
}
class _DailyCareScreenState extends State<DailyCareScreen> {
 int tab=0; String? petId; int _activityGoalMinutes=30;
 Future<void> add([Object? existing]) async {
  final pets=PetStore.instance.pets; if(pets.isEmpty)return;
  final v=await showModalBottomSheet<Object>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,backgroundColor:AppColors.surface,builder:(_)=>_CareForm(pets:pets,tab:tab,existing:existing));
  if(v is MealEntry){if(existing==null)DailyCareStore.instance.addMeal(v);else DailyCareStore.instance.updateMeal(v);}
  if(v is ActivityEntry){if(existing==null)DailyCareStore.instance.addActivity(v);else DailyCareStore.instance.updateActivity(v);}
  if(v is GroomingEntry){if(existing==null)DailyCareStore.instance.addGrooming(v);else DailyCareStore.instance.updateGrooming(v);}
 }
 @override Widget build(BuildContext context)=>AnimatedBuilder(animation:DailyCareStore.instance,builder:(context,_){
  final pets=PetStore.instance.pets;
  if(pets.isNotEmpty&&!pets.any((p)=>p.id==petId))petId=pets.first.id;
  final meals=DailyCareStore.instance.meals.where((e)=>petId==null||e.petId==petId).toList()..sort((a,b)=>b.dateTime.compareTo(a.dateTime));
  final activities=DailyCareStore.instance.activities.where((e)=>petId==null||e.petId==petId).toList()..sort((a,b)=>b.dateTime.compareTo(a.dateTime));
  final grooming=DailyCareStore.instance.grooming.where((e)=>petId==null||e.petId==petId).toList()..sort((a,b)=>b.date.compareTo(a.date));
  final now=DateTime.now();
  final mealCount=meals.where((e)=>sameDay(e.dateTime,now)).length;
  final minutes=activities.where((e)=>sameDay(e.dateTime,now)).fold<int>(0,(s,e)=>s+e.durationMinutes);
  return Scaffold(appBar:AppBar(title:const Text('Daily care')),floatingActionButton:pets.isEmpty?null:FloatingActionButton.extended(onPressed:add,backgroundColor:AppColors.primary,foregroundColor:Colors.white,icon:const Icon(LucideIcons.plus),label:Text(tab==0?'Log meal':tab==1?'Log activity':'Add grooming')),
   body:pets.isEmpty?const PetRequiredState():ListView(padding:const EdgeInsets.fromLTRB(AppSpacing.lg,AppSpacing.sm,AppSpacing.lg,100),children:[
    const Text('Build healthy routines, one day at a time.',style:TextStyle(color:AppColors.textMuted)),
    const SizedBox(height:AppSpacing.md),
    AppSelectField<String>(label:'Selected pet',value:petId!,items:pets.map((p)=>p.id).toList(),itemLabel:(id)=>pets.firstWhere((p)=>p.id==id).name,onChanged:(v)=>setState(()=>petId=v)),
    const SizedBox(height:AppSpacing.md),
    Row(children:[Expanded(child:_Metric(mealCount.toString(),'Meals today',LucideIcons.utensils)),const SizedBox(width:8),Expanded(child:_Metric(minutes.toString()+' min','Activity today',LucideIcons.activity)),const SizedBox(width:8),Expanded(child:_Metric(grooming.length.toString(),'Grooming logs',LucideIcons.sparkles))]),
    const SizedBox(height:AppSpacing.sm),
    PaworaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Row(children:[const Expanded(child:Text('Daily activity goal',style:TextStyle(fontWeight:FontWeight.w900,color:AppColors.text))),Text('${minutes.clamp(0,_activityGoalMinutes)} / $_activityGoalMinutes min',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:AppColors.primary))]),
     const SizedBox(height:7),
     LinearProgressIndicator(value:(minutes/_activityGoalMinutes).clamp(0.0,1.0).toDouble(),minHeight:7,borderRadius:BorderRadius.circular(8),backgroundColor:AppColors.surfaceSoft,color:AppColors.primary),
     Slider(value:_activityGoalMinutes.toDouble(),min:10,max:180,divisions:17,label:'$_activityGoalMinutes minutes',onChanged:(value)=>setState(()=>_activityGoalMinutes=value.round())),
    ])),
    const SizedBox(height:AppSpacing.md),
    SegmentedButton<int>(segments:const[ButtonSegment(value:0,label:Text('Feeding'),icon:Icon(LucideIcons.utensils)),ButtonSegment(value:1,label:Text('Activity'),icon:Icon(LucideIcons.footprints)),ButtonSegment(value:2,label:Text('Grooming'),icon:Icon(LucideIcons.sparkles))],selected:{tab},showSelectedIcon:false,onSelectionChanged:(v)=>setState(()=>tab=v.first)),
    const SizedBox(height:AppSpacing.md),
    if(tab==0)...[
     const _Heading('Meal history','Food, portion size and meal time.'),
     if(meals.isEmpty)const _Empty('No meals logged yet','Add breakfast, lunch, dinner or a treat to start a food diary.'),
     ...meals.map((e)=>_Record(icon:LucideIcons.utensils,title:e.food,subtitle:_petName(pets,e.petId)+' • '+e.mealType+' • '+dateTimeLabel(e.dateTime),details:['Portion: '+e.amount+' '+e.unit,if(e.brand.isNotEmpty)'Brand: '+e.brand,if(e.notes.isNotEmpty)e.notes],onEdit:()=>add(e),onDelete:()=>DailyCareStore.instance.removeMeal(e.id))),
    ]else if(tab==1)...[
     const _Heading('Activity history','Track walks, play, training and exercise.'),
     if(activities.isEmpty)const _Empty('No activities logged yet','Record duration and intensity to follow daily movement.'),
     ...activities.map((e)=>_Record(icon:LucideIcons.footprints,title:e.activity,subtitle:_petName(pets,e.petId)+' • '+dateTimeLabel(e.dateTime),details:['Duration: '+e.durationMinutes.toString()+' minutes • '+e.intensity,if(e.distanceKm!=null)'Distance: '+e.distanceKm.toString()+' km',if(e.notes.isNotEmpty)e.notes],onEdit:()=>add(e),onDelete:()=>DailyCareStore.instance.removeActivity(e.id))),
    ]else...[
     const _Heading('Grooming history','Keep baths, brushing and care appointments organised.'),
     if(grooming.isEmpty)const _Empty('No grooming records yet','Add a service and an optional next-due date.'),
     ...grooming.map((e)=>_Record(icon:LucideIcons.sparkles,title:e.service,subtitle:_petName(pets,e.petId)+' • '+dateLabel(e.date),details:[if(e.provider.isNotEmpty)'Provider: '+e.provider,if(e.nextDue!=null)'Next due: '+dateLabel(e.nextDue!),if(e.notes.isNotEmpty)e.notes],onEdit:()=>add(e),onDelete:()=>DailyCareStore.instance.removeGrooming(e.id))),
    ],
    const SizedBox(height:AppSpacing.lg),
    const Text('Use food portions and exercise targets recommended for your pet by a veterinarian. This log is for organisation, not medical advice.',style:TextStyle(fontSize:12,color:AppColors.textMuted,height:1.4)),
   ]));
 });
 bool sameDay(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
 String _petName(List<Pet> pets,String id)=>pets.where((p)=>p.id==id).firstOrNull?.name??'Pet';
}
class _Metric extends StatelessWidget {const _Metric(this.value,this.label,this.icon);final String value,label;final IconData icon;@override Widget build(BuildContext c)=>PaworaCard(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:AppColors.primary,size:19),const SizedBox(height:7),Text(value,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:18,color:AppColors.text)),Text(label,style:const TextStyle(fontSize:10,color:AppColors.textMuted))]));}
class _Heading extends StatelessWidget {const _Heading(this.title,this.subtitle);final String title,subtitle;@override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.only(bottom:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),Text(subtitle,style:const TextStyle(color:AppColors.textMuted,fontSize:12))]));}
class _Empty extends StatelessWidget {const _Empty(this.title,this.message);final String title,message;@override Widget build(BuildContext c)=>PaworaCard(child:Column(children:[const Icon(LucideIcons.heartHandshake,color:AppColors.primary,size:30),const SizedBox(height:8),Text(title,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),Text(message,textAlign:TextAlign.center,style:const TextStyle(color:AppColors.textMuted,fontSize:12))]));}
class _Record extends StatelessWidget {
 const _Record({required this.icon,required this.title,required this.subtitle,required this.details,required this.onEdit,required this.onDelete});
 final IconData icon;final String title,subtitle;final List<String> details;final VoidCallback onEdit,onDelete;
 @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.only(bottom:9),child:PaworaCard(child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:40,height:40,decoration:const BoxDecoration(color:AppColors.primarySoft,shape:BoxShape.circle),child:Icon(icon,color:AppColors.primary,size:20)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),Text(subtitle,style:const TextStyle(fontSize:11,color:AppColors.textMuted)),for(final d in details)Padding(padding:const EdgeInsets.only(top:4),child:Text(d,style:const TextStyle(fontSize:12,color:AppColors.text)))])),AppRecordActions(onEdit:onEdit,onDelete:onDelete)])));
 }
class _CareForm extends StatefulWidget {const _CareForm({required this.pets,required this.tab,this.existing});final List<Pet> pets;final int tab;final Object? existing;@override State<_CareForm> createState()=>_CareFormState();}
class _CareFormState extends State<_CareForm> {
 final keyForm=GlobalKey<FormState>();late String petId,choice;String unit='g',intensity='Moderate';
 late TextEditingController name,amount,brand,notes,duration,distance,provider;DateTime date=DateTime.now();DateTime? nextDue;
 static const mealTypes=['Breakfast','Lunch','Dinner','Snack / treat'];static const activities=['Walk','Play','Training','Run','Hiking','Riding','Other'];static const grooming=['Bath','Brushing','Hair trim','Nail trim','Ear cleaning','Dental care','Hoof care','Other'];static const units=['g','kg','ml','cup','piece','scoop'];
 @override void initState(){super.initState();final e=widget.existing;petId=e is MealEntry?e.petId:e is ActivityEntry?e.petId:e is GroomingEntry?e.petId:widget.pets.first.id;choice=e is MealEntry?e.mealType:e is ActivityEntry?(activities.contains(e.activity)?e.activity:'Other'):e is GroomingEntry?(grooming.contains(e.service)?e.service:'Other'):widget.tab==0?mealTypes.first:widget.tab==1?activities.first:grooming.first;name=TextEditingController(text:e is MealEntry?e.food:e is ActivityEntry?e.activity:e is GroomingEntry?e.service:'');amount=TextEditingController(text:e is MealEntry?e.amount:'');brand=TextEditingController(text:e is MealEntry?e.brand:'');notes=TextEditingController(text:e is MealEntry?e.notes:e is ActivityEntry?e.notes:e is GroomingEntry?e.notes:'');duration=TextEditingController(text:e is ActivityEntry?e.durationMinutes.toString():'');distance=TextEditingController(text:e is ActivityEntry?e.distanceKm?.toString()??'':'');provider=TextEditingController(text:e is GroomingEntry?e.provider:'');unit=e is MealEntry?e.unit:'g';intensity=e is ActivityEntry?e.intensity:'Moderate';date=e is MealEntry?e.dateTime:e is ActivityEntry?e.dateTime:e is GroomingEntry?e.date:DateTime.now();nextDue=e is GroomingEntry?e.nextDue:null;}
 @override void dispose(){for(final x in [name,amount,brand,notes,duration,distance,provider]){x.dispose();}super.dispose();}
 Future<void> pick({bool due=false})async{final d=await showDatePicker(context:context,initialDate:due?(nextDue??date.add(const Duration(days:30))):date,firstDate:DateTime(2000),lastDate:DateTime.now().add(const Duration(days:3650)));if(d!=null)setState(()=>due?nextDue=d:date=d);}
 void save(){if(!keyForm.currentState!.validate())return;final id=widget.existing is MealEntry?(widget.existing as MealEntry).id:widget.existing is ActivityEntry?(widget.existing as ActivityEntry).id:widget.existing is GroomingEntry?(widget.existing as GroomingEntry).id:DateTime.now().microsecondsSinceEpoch.toString();Object v;
  if(widget.tab==0){v=MealEntry(id:id,petId:petId,food:name.text.trim(),amount:amount.text.trim(),unit:unit,mealType:choice,dateTime:date,brand:brand.text.trim(),notes:notes.text.trim());}
  else if(widget.tab==1){v=ActivityEntry(id:id,petId:petId,activity:choice=='Other'?name.text.trim():choice,durationMinutes:int.parse(duration.text),dateTime:date,distanceKm:double.tryParse(distance.text),intensity:intensity,notes:notes.text.trim());}
  else{v=GroomingEntry(id:id,petId:petId,service:choice=='Other'?name.text.trim():choice,date:date,provider:provider.text.trim(),notes:notes.text.trim(),nextDue:nextDue);}
  Navigator.pop(context,v);
 }
 @override Widget build(BuildContext c)=>Padding(padding:EdgeInsets.fromLTRB(AppSpacing.lg,AppSpacing.sm,AppSpacing.lg,MediaQuery.viewInsetsOf(c).bottom+AppSpacing.lg),child:Form(key:keyForm,child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
  Text(widget.existing!=null?'Edit record':widget.tab==0?'Log a meal':widget.tab==1?'Log an activity':'Add grooming record',style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(height:AppSpacing.md),
  AppSelectField<String>(label:'Pet',value:petId,items:widget.pets.map((p)=>p.id).toList(),itemLabel:(id)=>widget.pets.firstWhere((p)=>p.id==id).name,onChanged:(v)=>setState(()=>petId=v)),const SizedBox(height:AppSpacing.md),
  if(widget.tab==0)...[label('Meal'),dropdown(mealTypes),const SizedBox(height:9),label('Food / item'),field(name,'e.g. Dry food, chicken, treats',required:true),const SizedBox(height:9),label('Portion amount'),Row(children:[Expanded(child:field(amount,'e.g. 120',required:true,number:true)),const SizedBox(width:8),Expanded(child:AppSelectField<String>(label:'Unit',value:unit,items:units,itemLabel:(v)=>v,onChanged:(v)=>setState(()=>unit=v)))]),const SizedBox(height:9),label('Brand'),field(brand,'Food brand')]
  else if(widget.tab==1)...[label('Activity'),dropdown(activities),const SizedBox(height:9),if(choice=='Other')...[label('Activity name'),field(name,'Describe activity',required:true),const SizedBox(height:9)],label('Duration (minutes)'),field(duration,'e.g. 30',required:true,number:true,integer:true),const SizedBox(height:9),label('Distance (km, optional)'),field(distance,'e.g. 2.5',number:true),const SizedBox(height:9),label('Intensity'),AppSelectField<String>(label:'Intensity',value:intensity,items:const ['Gentle','Moderate','Vigorous'],itemLabel:(v)=>v,onChanged:(v)=>setState(()=>intensity=v))]
  else...[label('Service'),dropdown(grooming),const SizedBox(height:9),if(choice=='Other')...[label('Service name'),field(name,'Describe service',required:true),const SizedBox(height:9)],label('Groomer / provider'),field(provider,'Name or salon'),const SizedBox(height:9),AppDateField(label:'Next due date (optional)',value:nextDue,onChanged:(v)=>setState(()=>nextDue=v))],
  const SizedBox(height:AppSpacing.md),AppDateField(label:widget.tab==2?'Service date':'Date',value:date,onChanged:(v){if(v!=null)setState(()=>date=v);}),const SizedBox(height:9),label('Notes (optional)'),TextFormField(controller:notes,maxLines:2,decoration:const InputDecoration(hintText:'Add details')),const SizedBox(height:AppSpacing.md),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:save,child:Text(widget.existing==null?'Save record':'Save changes')))
 ]))));
 Widget dropdown(List<String> values)=>AppSelectField<String>(label:'Select option',value:choice,items:values,itemLabel:(v)=>v,onChanged:(v)=>setState(()=>choice=v));
 Widget field(TextEditingController c,String hint,{bool required=false,bool number=false,bool integer=false})=>TextFormField(controller:c,keyboardType:number?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,validator:(v){if(required&&(v==null||v.trim().isEmpty))return'This field is required';if(number&&v!=null&&v.trim().isNotEmpty){final n=integer?int.tryParse(v):double.tryParse(v);if(n==null||n<=0)return'Enter a valid positive number';}return null;},decoration:InputDecoration(hintText:hint));
 Widget label(String s)=>Padding(padding:const EdgeInsets.only(bottom:5),child:Text(s,style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)));
}