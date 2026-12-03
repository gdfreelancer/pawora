import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_date_field.dart';
import '../../../../core/widgets/app_record_actions.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../data/wellness_store.dart';
import '../domain/wellness_entry.dart';

class PetWellnessScreen extends StatefulWidget {
  const PetWellnessScreen({super.key});
  @override State<PetWellnessScreen> createState()=>_PetWellnessScreenState();
}
class _PetWellnessScreenState extends State<PetWellnessScreen> {
  String? _petId;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:Listenable.merge([WellnessStore.instance,PetStore.instance]),builder:(context,_){
    final pets=PetStore.instance.pets;
    if(pets.isNotEmpty&&!pets.any((p)=>p.id==_petId))_petId=pets.first.id;
    final values=WellnessStore.instance.entries.where((e)=>_petId==null||e.petId==_petId).toList()..sort((a,b)=>b.date.compareTo(a.date));
    final today=values.where((e)=>_sameDay(e.date,DateTime.now())).toList();
    final water=today.fold<int>(0,(sum,e)=>sum+e.waterMl);
    return Scaffold(appBar:AppBar(title:const Text('Daily wellness')),floatingActionButton:pets.isEmpty?null:FloatingActionButton.extended(onPressed:()=>_edit(context,pets),icon:const Icon(LucideIcons.plus),label:const Text('Log wellness'),backgroundColor:AppColors.primary,foregroundColor:Colors.white),body:pets.isEmpty?const Center(child:Text('Add a pet first.')):ListView(padding:const EdgeInsets.all(AppSpacing.lg),children:[
      AppSelectField<String>(label:'Pet',value:_petId!,items:pets.map((p)=>p.id).toList(),itemLabel:(id)=>pets.firstWhere((p)=>p.id==id).name,onChanged:(v)=>setState(()=>_petId=v)),
      const SizedBox(height:AppSpacing.md),
      Row(children:[Expanded(child:_metric('Water today','${water} ml',LucideIcons.droplets)),const SizedBox(width:8),Expanded(child:_metric('Entries today',today.length.toString(),LucideIcons.heartPulse))]),
      const SizedBox(height:AppSpacing.lg),
      Text('Wellness history',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
      const SizedBox(height:AppSpacing.sm),
      if(values.isEmpty)const PaworaCard(child:Text('Track water intake, mood, appetite and behavior to notice changes over time.',style:TextStyle(color:AppColors.textMuted))),
      ...values.map((e){final pet=pets.where((p)=>p.id==e.petId).firstOrNull;return Padding(padding:const EdgeInsets.only(bottom:AppSpacing.sm),child:PaworaCard(child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(LucideIcons.heartPulse,color:AppColors.primary),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${pet?.name??'Pet'} • ${_date(e.date)}',style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),Text('${e.waterMl} ml water • ${e.mood} mood • ${e.appetite} appetite',style:const TextStyle(fontSize:12,color:AppColors.textMuted)),if(e.behavior.isNotEmpty)Text(e.behavior,style:const TextStyle(fontSize:12,color:AppColors.text)),if(e.notes.isNotEmpty)Text(e.notes,style:const TextStyle(fontSize:12,color:AppColors.textMuted))])),AppRecordActions(onEdit:()=>_edit(context,pets,existing:e),onDelete:()=>WellnessStore.instance.remove(e.id))])));}),
      const SizedBox(height:AppSpacing.sm),
      const Text('Water needs vary by species, size, diet, activity and health. Use this as a personal log, not a prescribed hydration target.',style:TextStyle(fontSize:11,color:AppColors.textMuted)),
    ]));
  });
  Widget _metric(String label,String value,IconData icon)=>PaworaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:AppColors.primary),const SizedBox(height:6),Text(value,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:18,color:AppColors.text)),Text(label,style:const TextStyle(fontSize:11,color:AppColors.textMuted))]));
  Future<void> _edit(BuildContext context,List<Pet> pets,{WellnessEntry? existing})async{final v=await showModalBottomSheet<WellnessEntry>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,backgroundColor:AppColors.surface,builder:(_)=>_WellnessForm(pets:pets,existing:existing));if(v==null)return;if(existing==null)WellnessStore.instance.add(v);else WellnessStore.instance.update(v);}
  bool _sameDay(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
  String _date(DateTime d)=>'${d.day}/${d.month}/${d.year}';
}
class _WellnessForm extends StatefulWidget{const _WellnessForm({required this.pets,this.existing});final List<Pet> pets;final WellnessEntry? existing;@override State<_WellnessForm> createState()=>_WellnessFormState();}
class _WellnessFormState extends State<_WellnessForm>{
  final _form=GlobalKey<FormState>();late String _petId,_mood,_appetite;late DateTime _date;late TextEditingController _water,_behavior,_notes;
  static const _moods=['Happy','Calm','Playful','Anxious','Low energy','Irritable','Unusual'];
  static const _appetites=['Normal','Increased','Reduced','No appetite'];
  @override void initState(){super.initState();final e=widget.existing;_petId=e?.petId??widget.pets.first.id;_mood=e?.mood??_moods.first;_appetite=e?.appetite??_appetites.first;_date=e?.date??DateTime.now();_water=TextEditingController(text:e?.waterMl.toString()??'');_behavior=TextEditingController(text:e?.behavior??'');_notes=TextEditingController(text:e?.notes??'');}
  @override void dispose(){_water.dispose();_behavior.dispose();_notes.dispose();super.dispose();}
  void _save(){if(!_form.currentState!.validate())return;Navigator.pop(context,WellnessEntry(id:widget.existing?.id??DateTime.now().microsecondsSinceEpoch.toString(),petId:_petId,date:_date,waterMl:int.parse(_water.text),mood:_mood,appetite:_appetite,behavior:_behavior.text.trim(),notes:_notes.text.trim()));}
  @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.fromLTRB(AppSpacing.lg,AppSpacing.sm,AppSpacing.lg,MediaQuery.viewInsetsOf(context).bottom+AppSpacing.lg),child:Form(key:_form,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(widget.existing==null?'Log daily wellness':'Edit wellness log',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
    const SizedBox(height:AppSpacing.md),
    AppSelectField<String>(label:'Pet',value:_petId,items:widget.pets.map((p)=>p.id).toList(),itemLabel:(id)=>widget.pets.firstWhere((p)=>p.id==id).name,onChanged:(v)=>setState(()=>_petId=v)),
    const SizedBox(height:10),
    TextFormField(controller:_water,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Water intake (ml)'),validator:(v){final n=int.tryParse(v??'');return n==null||n<0?'Enter zero or a positive amount':null;}),
    const SizedBox(height:10),
    AppSelectField<String>(label:'Mood / energy',value:_mood,items:_moods,itemLabel:(v)=>v,onChanged:(v)=>setState(()=>_mood=v)),
    const SizedBox(height:10),
    AppSelectField<String>(label:'Appetite',value:_appetite,items:_appetites,itemLabel:(v)=>v,onChanged:(v)=>setState(()=>_appetite=v)),
    const SizedBox(height:10),
    TextFormField(controller:_behavior,decoration:const InputDecoration(labelText:'Behavior observations')),
    const SizedBox(height:10),
    TextFormField(controller:_notes,maxLines:2,decoration:const InputDecoration(labelText:'Notes')),
    const SizedBox(height:10),
    AppDateField(label:'Date',value:_date,onChanged:(v){if(v!=null)setState(()=>_date=v);}),
    const SizedBox(height:AppSpacing.md),
    SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_save,child:const Text('Save wellness log'))),
  ]))));
}
