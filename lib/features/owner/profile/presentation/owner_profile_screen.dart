import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pawora_card.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../data/owner_profile_store.dart';

class OwnerProfileScreen extends StatefulWidget {
  const OwnerProfileScreen({super.key});
  @override
  State<OwnerProfileScreen> createState() => _OwnerProfileScreenState();
}

class _OwnerProfileScreenState extends State<OwnerProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _email, _phone, _address, _clinic, _instructions;
  late String _currencyCode;
  static const _currencies = ['INR', 'USD', 'AED', 'GBP', 'EUR', 'CAD', 'AUD'];
  @override
  void initState() {
    super.initState();
    final p = OwnerProfileStore.instance;
    _name = TextEditingController(text: p.name);
    _email = TextEditingController(text: p.email);
    _phone = TextEditingController(text: p.phone);
    _address = TextEditingController(text: p.address);
    _clinic = TextEditingController(text: p.preferredClinic);
    _instructions = TextEditingController(text: p.emergencyInstructions);
    _currencyCode = p.currencyCode;
  }
  @override
  void dispose() {
    for (final c in [_name,_email,_phone,_address,_clinic,_instructions]) { c.dispose(); }
    super.dispose();
  }
  void _save() {
    if (!_form.currentState!.validate()) return;
    OwnerProfileStore.instance.update(name:_name.text,email:_email.text,phone:_phone.text,address:_address.text,preferredClinic:_clinic.text,emergencyInstructions:_instructions.text,currencyCode:_currencyCode);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated for this app session.')));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Owner profile')),
    body: Form(key:_form,child:ListView(padding:const EdgeInsets.all(AppSpacing.lg),children:[
      PaworaCard(child:Row(children:[const CircleAvatar(radius:30,backgroundColor:AppColors.primarySoft,child:Icon(LucideIcons.userRound,color:AppColors.primary,size:27)),const SizedBox(width:AppSpacing.md),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(_name.text.isEmpty?'Pet Parent':_name.text,style:const TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),const Text('Pet owner contact and care preferences',style:TextStyle(fontSize:12,color:AppColors.textMuted))]))])),
      const SizedBox(height:AppSpacing.lg),
      _field('Full name',_name,required:true),_field('Email address',_email,type:TextInputType.emailAddress),_field('Phone number',_phone,type:TextInputType.phone),_field('Home address',_address,lines:2),_field('Preferred veterinary clinic',_clinic),_field('Emergency instructions',_instructions,lines:3),
      const SizedBox(height:AppSpacing.sm),
      const Text('Preferred currency',style:TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)),
      const SizedBox(height:5),
      AppSelectField<String>(label:'Currency',value:_currencyCode,items:_currencies,itemLabel:(value)=>value,onChanged:(value)=>setState(()=>_currencyCode=value)),
      const SizedBox(height:AppSpacing.md),
      SizedBox(width:double.infinity,child:ElevatedButton.icon(onPressed:_save,icon:const Icon(LucideIcons.check,size:18),label:const Text('Save profile'))),
      const SizedBox(height:AppSpacing.sm),
      const Text('Profile details are currently held in memory for this app session. They are not uploaded or saved to a database.',style:TextStyle(fontSize:11,color:AppColors.textMuted)),\n      const SizedBox(height:AppSpacing.lg),\n      PaworaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[\n        const Text('Help & app information',style:TextStyle(fontWeight:FontWeight.w900,color:AppColors.text)),\n        const SizedBox(height:AppSpacing.sm),\n        const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(LucideIcons.bellRing,color:AppColors.primary),title:Text('Reminders'),subtitle:Text('Manage default appointment and treatment reminders from More → Settings.')),\n        const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(LucideIcons.calendarDays,color:AppColors.primary),title:Text('Calendar'),subtitle:Text('Switch between day, week and month views to review pet appointments and treatment plans.')),\n        const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(LucideIcons.fileHeart,color:AppColors.primary),title:Text('Health reports'),subtitle:Text('Open a pet profile and use the report action to preview or share a PDF health summary.')),\n        const Divider(),\n        const Text('Pawora • Every Paw Matters',style:TextStyle(fontWeight:FontWeight.w800,color:AppColors.text)),\n        const Text('Version 1.0.0+1',style:TextStyle(fontSize:12,color:AppColors.textMuted)),\n      ])),
    ])),
  );
  Widget _field(String label,TextEditingController controller,{bool required=false,TextInputType type=TextInputType.text,int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:AppSpacing.md),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Padding(padding:const EdgeInsets.only(bottom:5),child:Text(label,style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.text))),TextFormField(controller:controller,keyboardType:type,minLines:lines,maxLines:lines,textCapitalization:TextCapitalization.sentences,validator:(v)=>required&&(v==null||v.trim().isEmpty)?'Enter $label':null,decoration:InputDecoration(hintText:label))]));
}
