import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../pets/data/pet_store.dart';
import '../../health/data/health_store.dart';
import '../../health/domain/health_models.dart';
import '../../health/presentation/health_record_detail_screens.dart';
import '../../health/presentation/vaccinations_screen.dart';
import '../../daily_care/data/daily_care_store.dart';
import '../../daily_care/presentation/daily_care_screen.dart';
import '../../additional/data/owner_additional_store.dart';
import '../../additional/domain/owner_additional_models.dart';

class OwnerNotificationsScreen extends StatefulWidget {
  const OwnerNotificationsScreen({super.key});
  @override State<OwnerNotificationsScreen> createState()=>_OwnerNotificationsScreenState();
}
class _OwnerNotificationsScreenState extends State<OwnerNotificationsScreen>{
  String _filter='All';
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:Listenable.merge([PetStore.instance,HealthStore.instance,OwnerAdditionalStore.instance,DailyCareStore.instance]),builder:(context,_){
    final pets=PetStore.instance.pets;final health=HealthStore.instance;final reminders=OwnerAdditionalStore.instance.reminders;final daily=DailyCareStore.instance;
    final events=<_Notice>[];
    for(final a in health.appointments){if(!a.reminderEnabled||a.status==CareStatus.cancelled||a.status==CareStatus.completed)continue;final pet=pets.where((p)=>p.id==a.petId).firstOrNull;final notifyAt=a.reminderCustomAt??a.dateTime.subtract(Duration(minutes:a.reminderLeadMinutes));events.add(_Notice(notifyAt,'Appointment reminder',a.type,pet?.name??'Pet',a.statusName??a.status.name,LucideIcons.calendarDays,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>OwnerAppointmentDetailScreen(appointmentId:a.id)))));}
    for(final t in health.treatments){if(!t.reminderEnabled||t.status==CareStatus.cancelled||t.status==CareStatus.completed)continue;final pet=pets.where((p)=>p.id==t.petId).firstOrNull;final notifyAt=t.reminderCustomAt??t.startDate.subtract(Duration(minutes:t.reminderLeadMinutes));events.add(_Notice(notifyAt,'Treatment reminder',t.name,pet?.name??'Pet',t.statusName??t.status.name,LucideIcons.pill,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>OwnerTreatmentDetailScreen(treatmentId:t.id)))));}
    for(final vaccine in health.vaccinations){final due=vaccine.nextDue;if(due==null)continue;final pet=pets.where((p)=>p.id==vaccine.petId).firstOrNull;events.add(_Notice(DateTime(due.year,due.month,due.day,9),'Vaccination due',vaccine.name,pet?.name??'Pet','Next dose',LucideIcons.syringe,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const VaccinationsScreen()))));}
    for(final grooming in daily.grooming){final due=grooming.nextDue;if(due==null)continue;final pet=pets.where((p)=>p.id==grooming.petId).firstOrNull;events.add(_Notice(DateTime(due.year,due.month,due.day,9),'Grooming due',grooming.service,pet?.name??'Pet','Next service',LucideIcons.sparkles,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const DailyCareScreen()))));}
    for(final r in reminders){if(r.completed)continue;final pet=pets.where((p)=>p.id==r.petId).firstOrNull;events.add(_Notice(r.dueAt,'Care reminder',r.title,pet?.name??'Pet',r.category,LucideIcons.bellRing,()=>_showReminderActions(context,r)));}
    events.sort((a,b)=>a.date.compareTo(b.date));
    final now=DateTime.now();
    final filtered=events.where((e)=>_filter=='All'||(_filter=='Overdue'&&e.date.isBefore(now))||(_filter=='Upcoming'&&!e.date.isBefore(now))).toList();
    return Scaffold(appBar:AppBar(title:const Text('Notifications')),body:ListView(padding:const EdgeInsets.all(AppSpacing.lg),children:[
      Wrap(spacing:8,children:['All','Upcoming','Overdue'].map((v)=>ChoiceChip(label:Text(v),selected:_filter==v,onSelected:(_)=>setState(()=>_filter=v),showCheckmark:false,selectedColor:AppColors.primarySoft,side:BorderSide(color:_filter==v?AppColors.primary:AppColors.border))).toList()),
      const SizedBox(height:AppSpacing.md),
      Row(children:[Expanded(child:Text('Reminders and schedules',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),Text('${filtered.length} items',style:const TextStyle(fontSize:12,color:AppColors.textMuted))]),
      const SizedBox(height:AppSpacing.sm),
      if(filtered.isEmpty)const PaworaCard(child:Text('You are all caught up. No matching reminders or scheduled visits.',style:TextStyle(color:AppColors.textMuted))),
      ...filtered.map((e){final overdue=e.date.isBefore(now);return Padding(padding:const EdgeInsets.only(bottom:AppSpacing.sm),child:InkWell(onTap:e.onTap,borderRadius:BorderRadius.circular(16),child:PaworaCard(child:Row(children:[
        Container(width:40,height:40,decoration:const BoxDecoration(color:AppColors.primarySoft,shape:BoxShape.circle),child:Icon(e.icon,color:AppColors.primary)),
        const SizedBox(width:AppSpacing.sm),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(e.title,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),
          Text('${e.kind} • ${e.petName} • ${_date(e.date)}',style:const TextStyle(fontSize:11,color:AppColors.textMuted)),
          Text(e.status,style:TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:overdue?AppColors.error:AppColors.primary)),
        ])),
        const Icon(LucideIcons.chevronRight,color:AppColors.textMuted),
      ]))));}),
    ]));
  });
  Future<void> _showReminderActions(BuildContext context,CareReminder reminder)async{
    await showModalBottomSheet<void>(context:context,showDragHandle:true,useSafeArea:true,builder:(ctx)=>Padding(padding:const EdgeInsets.all(AppSpacing.lg),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(reminder.title,style:Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
      Text('${reminder.category} • ${_date(reminder.dueAt)}',style:const TextStyle(color:AppColors.textMuted)),
      const SizedBox(height:AppSpacing.md),
      ListTile(leading:const Icon(LucideIcons.check,color:AppColors.primary),title:const Text('Mark completed'),onTap:(){OwnerAdditionalStore.instance.toggleReminder(reminder.id);Navigator.pop(ctx);}),
      ListTile(leading:const Icon(LucideIcons.bellRing,color:AppColors.primary),title:const Text('Snooze 1 hour'),onTap:(){OwnerAdditionalStore.instance.snoozeReminder(reminder.id,const Duration(hours:1));Navigator.pop(ctx);}),
      ListTile(leading:const Icon(LucideIcons.bell,color:AppColors.primary),title:const Text('Snooze until tomorrow'),onTap:(){OwnerAdditionalStore.instance.snoozeReminder(reminder.id,const Duration(days:1));Navigator.pop(ctx);}),
    ])));
  }
  String _date(DateTime d)=>'${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year} • ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
}
class _Notice{const _Notice(this.date,this.kind,this.title,this.petName,this.status,this.icon,this.onTap);final DateTime date;final String kind,title,petName,status;final IconData icon;final VoidCallback onTap;}
