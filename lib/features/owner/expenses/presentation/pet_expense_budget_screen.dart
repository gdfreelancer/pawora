import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_record_actions.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../pets/data/pet_store.dart';
import '../../pets/domain/pet.dart';
import '../../profile/data/owner_profile_store.dart';
import '../data/pet_expense_store.dart';

class PetExpenseBudgetScreen extends StatefulWidget {
  const PetExpenseBudgetScreen({super.key});
  @override State<PetExpenseBudgetScreen> createState()=>_PetExpenseBudgetScreenState();
}
class _PetExpenseBudgetScreenState extends State<PetExpenseBudgetScreen>{
  DateTime _month=DateTime(DateTime.now().year,DateTime.now().month);
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:Listenable.merge([PetExpenseStore.instance,PetStore.instance,OwnerProfileStore.instance]),builder:(context,_){
    final pets=PetStore.instance.pets;final store=PetExpenseStore.instance;
    final budgets=store.budgets.where((b)=>b.month.year==_month.year&&b.month.month==_month.month).toList();
    return Scaffold(appBar:AppBar(title:const Text('Expense budgets'),actions:[IconButton(onPressed:()=>_shift(-1),icon:const Icon(LucideIcons.chevronLeft)),IconButton(onPressed:()=>_shift(1),icon:const Icon(LucideIcons.chevronRight))]),floatingActionButton:FloatingActionButton.extended(onPressed:pets.isEmpty?null:()=>_edit(context,pets),icon:const Icon(LucideIcons.plus),label:const Text('Set budget'),backgroundColor:AppColors.primary,foregroundColor:Colors.white),body:ListView(padding:const EdgeInsets.all(AppSpacing.lg),children:[
      Center(child:Text(_monthLabel(_month),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:AppColors.text))),
      const SizedBox(height:AppSpacing.md),
      if(pets.isEmpty)const PaworaCard(child:Text('Add a pet before setting a budget.',style:TextStyle(color:AppColors.textMuted))),
      if(budgets.isEmpty&&pets.isNotEmpty)const PaworaCard(child:Text('No budgets for this month yet. Set an overall or pet-specific monthly budget.',style:TextStyle(color:AppColors.textMuted))),
      ...budgets.map((budget){
        final actual=store.expenses.where((e)=>e.date.year==_month.year&&e.date.month==_month.month&&(budget.petId==null||e.petId==budget.petId)).fold<double>(0,(sum,e)=>sum+e.amount);
        final pet=budget.petId==null?null:pets.where((p)=>p.id==budget.petId).firstOrNull;
        final ratio=(actual/budget.amount).clamp(0.0,1.0).toDouble();
        final over=actual>budget.amount;
        return Padding(padding:const EdgeInsets.only(bottom:AppSpacing.sm),child:PaworaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Expanded(child:Text(pet?.name??'All pets',style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text))),AppRecordActions(onEdit:()=>_edit(context,pets,existing:budget),onDelete:()=>store.removeBudget(budget.id))]),
          const SizedBox(height:5),Text('Budget ${OwnerProfileStore.instance.currencySymbol}${budget.amount.toStringAsFixed(2)} • Spent ${OwnerProfileStore.instance.currencySymbol}${actual.toStringAsFixed(2)}',style:const TextStyle(fontSize:12,color:AppColors.textMuted)),
          const SizedBox(height:8),ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:ratio,minHeight:9,backgroundColor:AppColors.surfaceSoft,color:over?AppColors.error:AppColors.primary)),
          const SizedBox(height:5),Text(over?'Over budget by ${OwnerProfileStore.instance.currencySymbol}${(actual-budget.amount).toStringAsFixed(2)}':'${OwnerProfileStore.instance.currencySymbol}${(budget.amount-actual).toStringAsFixed(2)} remaining',style:TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:over?AppColors.error:AppColors.success)),
        ])));
      }),
      const SizedBox(height:AppSpacing.md),const Text('Budget totals are calculated from the expense entries currently available in this app session.',style:TextStyle(fontSize:11,color:AppColors.textMuted)),
    ]));
  });
  void _shift(int value)=>setState(()=>_month=DateTime(_month.year,_month.month+value));
  String _monthLabel(DateTime d)=>' ${_months[d.month-1]} ${d.year}';
  static const _months=['January','February','March','April','May','June','July','August','September','October','November','December'];
  Future<void> _edit(BuildContext context,List<Pet> pets,{PetExpenseBudget? existing})async{
    final value=await showModalBottomSheet<PetExpenseBudget>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,backgroundColor:AppColors.surface,builder:(_)=>_BudgetForm(pets:pets,month:_month,existing:existing));
    if(value!=null)PetExpenseStore.instance.saveBudget(value);
  }
}
class _BudgetForm extends StatefulWidget{const _BudgetForm({required this.pets,required this.month,this.existing});final List<Pet> pets;final DateTime month;final PetExpenseBudget? existing;@override State<_BudgetForm> createState()=>_BudgetFormState();}
class _BudgetFormState extends State<_BudgetForm>{
  final _form=GlobalKey<FormState>();late String _pet;late TextEditingController _amount;
  @override void initState(){super.initState();_pet=widget.existing?.petId??'all';_amount=TextEditingController(text:widget.existing?.amount.toString()??'');}
  @override void dispose(){_amount.dispose();super.dispose();}
  void _save(){if(!_form.currentState!.validate())return;final petId=_pet=='all'?null:_pet;final id=widget.existing?.id??'${widget.month.year}-${widget.month.month}-${petId??'all'}';Navigator.pop(context,PetExpenseBudget(id:id,amount:double.parse(_amount.text),month:widget.month,petId:petId));}
  @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.fromLTRB(AppSpacing.lg,AppSpacing.md,AppSpacing.lg,MediaQuery.viewInsetsOf(context).bottom+AppSpacing.lg),child:Form(key:_form,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(widget.existing==null?'Set monthly budget':'Edit monthly budget',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
    const SizedBox(height:AppSpacing.md),
    AppSelectField<String>(label:'Budget for',value:_pet,items:['all',...widget.pets.map((p)=>p.id)],itemLabel:(id)=>id=='all'?'All pets':widget.pets.firstWhere((p)=>p.id==id).name,onChanged:(v)=>setState(()=>_pet=v)),
    const SizedBox(height:AppSpacing.md),
    TextFormField(controller:_amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Monthly budget (${OwnerProfileStore.instance.currencySymbol})',prefixText:'${OwnerProfileStore.instance.currencySymbol} '),validator:(v){final n=double.tryParse(v??'');return n==null||n<=0?'Enter an amount greater than zero':null;}),
    const SizedBox(height:AppSpacing.md),
    SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_save,child:const Text('Save budget'))),
  ])));
}
