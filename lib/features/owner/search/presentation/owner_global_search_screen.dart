import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../..//pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../../pets/presentation/pet_detail_screen.dart';
import '../../health/data/health_store.dart';
import '../../health/domain/health_models.dart';
import '../../health/presentation/health_record_detail_screens.dart';

class OwnerGlobalSearchScreen extends StatefulWidget {
  const OwnerGlobalSearchScreen({super.key});
  @override State<OwnerGlobalSearchScreen> createState()=>_OwnerGlobalSearchScreenState();
}
class _OwnerGlobalSearchScreenState extends State<OwnerGlobalSearchScreen>{
  final _query=TextEditingController();
  String _filter='All';
  @override void dispose(){_query.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:Listenable.merge([PetStore.instance,HealthStore.instance]),builder:(context,_){
    final q=_query.text.trim().toLowerCase();final pets=PetStore.instance.pets;final h=HealthStore.instance;
    final results=<_SearchResult>[];
    if(_filter=='All'||_filter=='Pets')for(final p in pets){if(q.isEmpty||[p.name,p.speciesLabel,p.breed,p.microchip,p.allergies,p.chronicConditions].any((v)=>v.toLowerCase().contains(q)))results.add(_SearchResult('Pet',p.name,'${p.speciesLabel} • ${p.breed} • ${p.status.label}',LucideIcons.pawPrint,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PetDetailScreen(pet:p,onUpdated:PetStore.instance.update,onDeleted:()=>PetStore.instance.remove(p.id)))));}
    if(_filter=='All'||_filter=='Appointments')for(final a in h.appointments){final pet=pets.where((p)=>p.id==a.petId).firstOrNull;if(q.isEmpty||[a.type,a.reason,a.clinic,a.vetName,pet?.name??''].any((v)=>v.toLowerCase().contains(q)))results.add(_SearchResult('Appointment',a.type,'${pet?.name??'Pet'} • ${_date(a.dateTime)}',LucideIcons.calendarDays,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>OwnerAppointmentDetailScreen(appointmentId:a.id)))));}
    if(_filter=='All'||_filter=='Treatments')for(final t in h.treatments){final pet=pets.where((p)=>p.id==t.petId).firstOrNull;if(q.isEmpty||[t.name,t.diagnosis,t.dosage,t.instructions,pet?.name??''].any((v)=>v.toLowerCase().contains(q)))results.add(_SearchResult('Treatment',t.name,'${pet?.name??'Pet'} • ${t.dosage} • ${t.frequency}',LucideIcons.pill,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>OwnerTreatmentDetailScreen(treatmentId:t.id)))));}
    if(_filter=='All'||_filter=='Vaccinations')for(final v in h.vaccinations){final pet=pets.where((p)=>p.id==v.petId).firstOrNull;if(q.isEmpty||[v.name,v.veterinarian,pet?.name??''].any((x)=>x.toLowerCase().contains(q)))results.add(_SearchResult('Vaccination',v.name,'${pet?.name??'Pet'} • ${_date(v.administeredOn)}',LucideIcons.syringe,null));}
    if(_filter=='All'||_filter=='Medical records')for(final r in h.records){final pet=pets.where((p)=>p.id==r.petId).firstOrNull;if(q.isEmpty||[r.title,r.type,r.diagnosis,r.symptoms,r.treatment,r.veterinarian,pet?.name??''].any((x)=>x.toLowerCase().contains(q)))results.add(_SearchResult('Medical record',r.title,'${pet?.name??'Pet'} • ${_date(r.date)}',LucideIcons.fileHeart,null));}
    results.sort((a,b)=>a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    const filters=['All','Pets','Appointments','Treatments','Vaccinations','Medical records'];
    return Scaffold(appBar:AppBar(title:const Text('Search Pawora')),body:Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(AppSpacing.lg,AppSpacing.md,AppSpacing.lg,AppSpacing.sm),child:TextField(controller:_query,onChanged:(_)=>setState((){}),autofocus:true,decoration:InputDecoration(prefixIcon:const Icon(LucideIcons.search,color:AppColors.primary),hintText:'Search pets, clinics, medicines, records...',suffixIcon:_query.text.isEmpty?null:IconButton(onPressed:(){_query.clear();setState((){});},icon:const Icon(LucideIcons.x))))),
      SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:AppSpacing.lg),children:filters.map((f)=>Padding(padding:const EdgeInsets.only(right:7),child:ChoiceChip(label:Text(f),selected:_filter==f,onSelected:(_)=>setState(()=>_filter=f),showCheckmark:false,selectedColor:AppColors.primarySoft,side:BorderSide(color:_filter==f?AppColors.primary:AppColors.border)))).toList())),
      Expanded(child:results.isEmpty?Center(child:Text(q.isEmpty?'Start typing to search your pet care records.':'No matching records found.',style:const TextStyle(color:AppColors.textMuted))):ListView.separated(padding:const EdgeInsets.all(AppSpacing.lg),itemCount:results.length,separatorBuilder:(_,__)=>const SizedBox(height:AppSpacing.sm),itemBuilder:(context,i){final e=results[i];return InkWell(onTap:e.open,borderRadius:BorderRadius.circular(16),child:PaworaCard(child:Row(children:[Container(width:40,height:40,decoration:const BoxDecoration(color:AppColors.primarySoft,shape:BoxShape.circle),child:Icon(e.icon,color:AppColors.primary)),const SizedBox(width:AppSpacing.sm),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e.title,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),Text('${e.kind} • ${e.subtitle}',style:const TextStyle(fontSize:11,color:AppColors.textMuted))])),const Icon(LucideIcons.chevronRight,color:AppColors.textMuted)])));})),
    ]));
  });
  String _date(DateTime d)=>'${d.day}/${d.month}/${d.year}';
}
class _SearchResult{const _SearchResult(this.kind,this.title,this.subtitle,this.icon,this.open);final String kind,title,subtitle;final IconData icon;final VoidCallback? open;}
