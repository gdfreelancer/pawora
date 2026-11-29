import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../domain/health_models.dart';
String dateLabel(DateTime d)=>'${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
String dateTimeLabel(DateTime d)=>'${dateLabel(d)} • ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
String statusLabel(CareStatus s)=>switch(s){CareStatus.upcoming=>'Upcoming',CareStatus.active=>'Active',CareStatus.completed=>'Completed',CareStatus.cancelled=>'Cancelled',CareStatus.missed=>'Missed'};
class HealthSectionTitle extends StatelessWidget {const HealthSectionTitle(this.title,{super.key,this.action,this.onAction});final String title;final String? action;final VoidCallback? onAction;@override Widget build(BuildContext c)=>Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Expanded(child:Text(title,style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),if(action!=null)TextButton(onPressed:onAction,child:Text(action!))]);}
class HealthEmptyState extends StatelessWidget {const HealthEmptyState({super.key,required this.title,required this.message,required this.action,required this.onTap});final String title,message,action;final VoidCallback onTap;@override Widget build(BuildContext c)=>Center(child:Padding(padding:const EdgeInsets.all(AppSpacing.xl),child:Column(mainAxisSize:MainAxisSize.min,children:[Container(width:88,height:88,decoration:const BoxDecoration(color:AppColors.secondarySoft,shape:BoxShape.circle),child:const Icon(LucideIcons.heartPulse,size:38,color:AppColors.primary)),const SizedBox(height:AppSpacing.md),Text(title,style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(height:AppSpacing.xs),Text(message,textAlign:TextAlign.center,style:const TextStyle(color:AppColors.textMuted,height:1.45)),const SizedBox(height:AppSpacing.md),ElevatedButton.icon(onPressed:onTap,icon:const Icon(LucideIcons.plus,size:18),label:Text(action))])));}
class CareStatusChip extends StatelessWidget {const CareStatusChip(this.status,{super.key});final CareStatus status;@override Widget build(BuildContext c){final color=switch(status){CareStatus.completed=>AppColors.success,CareStatus.cancelled=>AppColors.textMuted,CareStatus.missed=>AppColors.error,CareStatus.active=>AppColors.primary,CareStatus.upcoming=>AppColors.warning};return DecoratedBox(decoration:BoxDecoration(color:color.withValues(alpha:.14),borderRadius:BorderRadius.circular(20)),child:Padding(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),child:Text(statusLabel(status),style:TextStyle(color:color,fontSize:11,fontWeight:FontWeight.w800))));}}
class PetRequiredState extends StatelessWidget {const PetRequiredState({super.key});@override Widget build(BuildContext c)=>const Center(child:Padding(padding:EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(LucideIcons.pawPrint,size:42,color:AppColors.primary),SizedBox(height:12),Text('Add a pet first',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:AppColors.text)),SizedBox(height:6),Text('Create a pet profile in My Pets before adding health information.',textAlign:TextAlign.center,style:TextStyle(color:AppColors.textMuted))])));}
Widget healthInfoRow(String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Row(children:[Expanded(child:Text(label,style:const TextStyle(color:AppColors.textMuted,fontSize:13))),Text(value,style:const TextStyle(color:AppColors.text,fontWeight:FontWeight.w800,fontSize:13))]));

extension HealthIterableFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final cursor = iterator;
    return cursor.moveNext() ? cursor.current : null;
  }
}
