

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:url_launcher/url_launcher.dart';

import 'login_screen.dart';
import 'assistant_screen.dart';

Future<void> main() async {
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp();
runApp(const NyayaMitraApp());
}

class NyayaMitraApp extends StatelessWidget {
const NyayaMitraApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
title: 'NyayaMitra',
theme: ThemeData(
colorScheme: ColorScheme.fromSeed(
seedColor: const Color(0xFF174A70),
),
useMaterial3: true,
),
initialRoute: '/',
routes: {
'/': (context) => const LoginScreen(),
'/home': (context) => const HomeScreen(),
},
);
}
}

class HomeScreen extends StatefulWidget {
const HomeScreen({super.key});

@override
State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
final TextEditingController searchController = TextEditingController();

int selectedIndex = 0;

final List<Map<String, dynamic>> categories = [
{'title': 'Women Rights', 'icon': Icons.woman},
{'title': 'Cybercrime', 'icon': Icons.security},
{'title': 'Consumer Rights', 'icon': Icons.shopping_bag},
{'title': 'Constitution', 'icon': Icons.account_balance},
{'title': 'Labour Laws', 'icon': Icons.work},
{'title': 'Legal Aid', 'icon': Icons.gavel},
];

final List<Map<String, String>> topics = [
{
'title': 'Know Your Rights',
'description':
'Understand fundamental rights and important legal protections.',
},
{
'title': 'Online Safety',
'description':
'Learn about cybercrime awareness and official reporting resources.',
},
{
'title': 'Free Legal Assistance',
'description':
'Find official resources for accessing legal aid in India.',
},
];

@override
void dispose() {
searchController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
final query = searchController.text.toLowerCase();

final filteredCategories = categories.where((category) {
return category['title']
    .toString()
    .toLowerCase()
    .contains(query);
}).toList();

return Scaffold(
appBar: AppBar(
backgroundColor: const Color(0xFF174A70),
foregroundColor: Colors.white,
title: const Row(
children: [
Icon(Icons.balance, size: 30),
SizedBox(width: 10),
Text(
'NyayaMitra',
style: TextStyle(fontWeight: FontWeight.bold),
),
],
),
actions: [
IconButton(
tooltip: 'Logout',
icon: const Icon(Icons.logout),
onPressed: () {
Navigator.pushNamedAndRemoveUntil(
context,
'/',
(route) => false,
);
},
),
],
),
body: IndexedStack(
index: selectedIndex,
children: [
_buildHome(filteredCategories),
_buildChat(),
const ComplaintGeneratorScreen(),
_buildAbout(),
],
),
bottomNavigationBar: NavigationBar(
selectedIndex: selectedIndex,
onDestinationSelected: (index) {
setState(() => selectedIndex = index);
},
destinations: const [
NavigationDestination(
icon: Icon(Icons.home_outlined),
selectedIcon: Icon(Icons.home),
label: 'Home',
),
NavigationDestination(
icon: Icon(Icons.chat_outlined),
selectedIcon: Icon(Icons.chat),
label: 'Ask',
),
NavigationDestination(
icon: Icon(Icons.description_outlined),
selectedIcon: Icon(Icons.description),
label: 'Generate',
),
NavigationDestination(
icon: Icon(Icons.info_outline),
selectedIcon: Icon(Icons.info),
label: 'About',
),
],
),
);
}

Widget _buildHome(List<Map<String, dynamic>> filteredCategories) {
return ListView(
padding: const EdgeInsets.all(18),
children: [
const Text(
'Your Legal Awareness Companion',
style: TextStyle(
fontSize: 25,
fontWeight: FontWeight.bold,
color: Color(0xFF174A70),
),
),
const SizedBox(height: 8),
const Text(
'Understand your rights. Find reliable legal resources.',
style: TextStyle(
fontSize: 15,
color: Colors.black54,
),
),
const SizedBox(height: 22),
TextField(
controller: searchController,
onChanged: (_) => setState(() {}),
decoration: InputDecoration(
hintText: 'Search legal categories...',
prefixIcon: const Icon(Icons.search),
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(14),
borderSide: BorderSide.none,
),
),
),
const SizedBox(height: 24),
const Text(
'Explore Legal Topics',
style: TextStyle(
fontSize: 19,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 14),
GridView.builder(
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
itemCount: filteredCategories.length,
gridDelegate:
const SliverGridDelegateWithFixedCrossAxisCount(
crossAxisCount: 2,
crossAxisSpacing: 12,
mainAxisSpacing: 12,
childAspectRatio: 1.35,
),
itemBuilder: (context, index) {
final category = filteredCategories[index];

return Card(
color: Colors.white,
elevation: 1,
child: InkWell(
borderRadius: BorderRadius.circular(12),
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) => LegalCategoryScreen(
category: category['title'] as String,
icon: category['icon'] as IconData,
),
),
);
},
child: Padding(
padding: const EdgeInsets.all(12),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(
category['icon'] as IconData,
size: 32,
color: const Color(0xFF174A70),
),
const SizedBox(height: 10),
Text(
category['title'] as String,
textAlign: TextAlign.center,
style: const TextStyle(
fontWeight: FontWeight.w600,
),
),
],
),
),
),
);
},
),
if (filteredCategories.isEmpty)
const Padding(
padding: EdgeInsets.all(16),
child: Text('No matching legal categories found.'),
),
const SizedBox(height: 26),
const Text(
'Useful Resources',
style: TextStyle(
fontSize: 19,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
...topics.map(
(topic) => Card(
color: Colors.white,
child: ListTile(
leading: const Icon(
Icons.menu_book,
color: Color(0xFF174A70),
),
title: Text(
topic['title']!,
style: const TextStyle(fontWeight: FontWeight.w600),
),
subtitle: Text(topic['description']!),
trailing: const Icon(
Icons.arrow_forward_ios,
size: 16,
),
onTap: () => _showResource(topic),
),
),
),
const SizedBox(height: 12),
const Text(
'Educational information only. Verify legal details '
'with official sources or a qualified legal professional.',
style: TextStyle(fontSize: 12, color: Colors.black54),
),
],
);
}

Widget _buildChat() {
return Center(
child: Padding(
padding: const EdgeInsets.all(24),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
const Icon(
Icons.chat,
size: 65,
color: Color(0xFF174A70),
),
const SizedBox(height: 16),
const Text(
'Ask NyayaMitra',
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 8),
const Text(
'Ask questions about Indian laws, legal rights, '
'cybercrime, and legal procedures in simple language.',
textAlign: TextAlign.center,
),
const SizedBox(height: 20),
FilledButton.icon(
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) => const AssistantScreen(),
),
);
},
icon: const Icon(Icons.chat),
label: const Text('Start AI Chat'),
),
],
),
),
);
}

Widget _buildSaved() {
return const Center(
child: Padding(
padding: EdgeInsets.all(24),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Icon(Icons.bookmark_outline, size: 60),
SizedBox(height: 12),
Text(
'Saved Resources',
style: TextStyle(
fontSize: 22,
fontWeight: FontWeight.bold,
),
),
SizedBox(height: 8),
Text(
'Your bookmark feature will be connected to storage next.',
textAlign: TextAlign.center,
),
],
),
),
);
}

Widget _buildAbout() {
return const Padding(
padding: EdgeInsets.all(24),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(
Icons.balance,
size: 70,
color: Color(0xFF174A70),
),
SizedBox(height: 16),
Text(
'About NyayaMitra',
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
),
),
SizedBox(height: 12),
Text(
'NyayaMitra aims to make legal awareness more accessible '
'through simple explanations, legal resources, and '
'technology-assisted information access.',
textAlign: TextAlign.center,
),
],
),
);
}

void _showResource(Map<String, String> topic) {
showDialog(
context: context,
builder: (context) => AlertDialog(
title: Text(topic['title']!),
content: Text(topic['description']!),
actions: [
TextButton(
onPressed: () => Navigator.pop(context),
child: const Text('Close'),
),
],
),
);
}
}

// ------------------------------------------------------------------
// LEGAL CATEGORY SCREEN
// Shows Acts, relevant sections, explanations and official references.
// ------------------------------------------------------------------

class LegalCategoryScreen extends StatelessWidget {
final String category;
final IconData icon;

const LegalCategoryScreen({
super.key,
required this.category,
required this.icon,
});

static const Color primaryColor = Color(0xFF174A70);

static const String indiaCodeUrl = 'https://www.indiacode.nic.in/';

static const Map<String, List<Map<String, String>>> legalData = {
'Women Rights': [
{
'act': 'Protection of Women from Domestic Violence Act, 2005',
'sections': 'Sections 3, 17–23 and 31',
'summary':
'Addresses domestic violence and provides legal protections '
'and remedies, including protection and residence orders '
'and other reliefs where applicable.',
},
{
'act': 'Dowry Prohibition Act, 1961',
'sections': 'Sections 3 and 4',
'summary':
'Provides penalties relating to giving, taking or abetting '
'the giving or taking of dowry, and demanding dowry.',
},
{
'act': 'Bharatiya Nyaya Sanhita, 2023',
'sections': 'Sections 80 and 85',
'summary':
'Includes provisions concerning dowry death and cruelty '
'by a husband or his relatives, subject to the statutory '
'requirements of each provision.',
},
],
'Cybercrime': [
{
'act': 'Information Technology Act, 2000',
'sections': 'Sections 43, 66, 66C, 66D and 66E',
'summary':
'Covers specified unauthorised computer-related acts, '
'identity theft, cheating by personation using computer '
'resources and violation of privacy, as applicable.',
},
{
'act': 'Bharatiya Nyaya Sanhita, 2023',
'sections': 'Sections 318 and 351',
'summary':
'Contains provisions relating to cheating and criminal '
'intimidation. Application depends on the facts of the case.',
},
{
'act': 'How to report cybercrime',
'sections': 'National Cyber Crime Reporting Portal',
'summary':
'Use the official portal to report eligible cybercrime '
'complaints. In an emergency, contact the appropriate '
'local emergency service.',
},
],
'Consumer Rights': [
{
'act': 'Consumer Protection Act, 2019',
'sections': 'Sections 2, 35, 38 and 39',
'summary':
'Defines consumer-related terms and provides a framework '
'for complaints and remedies before consumer commissions.',
},
{
'act': 'Consumer Protection Act, 2019',
'sections': 'Sections 18 and 89–90',
'summary':
'Covers functions of the Central Consumer Protection Authority '
'and specified offences and penalties.',
},
],
'Constitution': [
{
'act': 'Constitution of India',
'sections': 'Article 14',
'summary':
'Provides for equality before the law and equal protection '
'of the laws within the scope of the Constitution.',
},
{
'act': 'Constitution of India',
'sections': 'Article 19',
'summary':
'Protects specified freedoms for citizens, subject to the '
'constitutional restrictions applicable to each freedom.',
},
{
'act': 'Constitution of India',
'sections': 'Article 21',
'summary':
'Protects life and personal liberty except according to '
'procedure established by law.',
},
{
'act': 'Constitution of India',
'sections': 'Articles 32 and 226',
'summary':
'Provide constitutional remedies through the Supreme Court '
'and High Courts, respectively, subject to their jurisdiction.',
},
],
'Labour Laws': [
{
'act': 'Sexual Harassment of Women at Workplace Act, 2013',
'sections': 'Sections 4, 9, 11 and 19',
'summary':
'Provides a framework for prevention and redressal of '
'sexual harassment at workplaces, including complaint '
'mechanisms and employer duties.',
},
{
'act': 'Code on Wages, 2019',
'sections': 'Relevant wage and payment provisions',
'summary':
'Consolidates specified wage-related laws. Check the official '
'source for commencement notifications and provisions '
'applicable to the relevant date and situation.',
},
],
'Legal Aid': [
{
'act': 'Legal Services Authorities Act, 1987',
'sections': 'Sections 12 and 13',
'summary':
'Sets out categories of people eligible for legal services '
'and conditions for entitlement to legal aid.',
},
{
'act': 'Legal Services Authorities Act, 1987',
'sections': 'Sections 19–22',
'summary':
'Contains provisions concerning Lok Adalats and related '
'procedures and powers.',
},
{
'act': 'Free legal services',
'sections': 'National Legal Services Authority (NALSA)',
'summary':
'Eligible people may approach the relevant legal services '
'authority for assistance. Eligibility and services depend '
'on applicable rules and circumstances.',
},
],
};

@override
Widget build(BuildContext context) {
final acts = legalData[category] ?? [];

return Scaffold(
appBar: AppBar(
title: Text(category),
backgroundColor: primaryColor,
foregroundColor: Colors.white,
),
body: ListView(
padding: const EdgeInsets.all(18),
children: [
Container(
width: double.infinity,
padding: const EdgeInsets.all(20),
decoration: BoxDecoration(
color: primaryColor,
borderRadius: BorderRadius.circular(16),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Icon(icon, color: Colors.white, size: 38),
const SizedBox(height: 12),
Text(
category,
style: const TextStyle(
color: Colors.white,
fontSize: 23,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 8),
const Text(
'Learn about relevant Indian laws, sections, and '
'their general purpose.',
style: TextStyle(
color: Colors.white,
fontSize: 14,
),
),
],
),
),
const SizedBox(height: 22),
Text(
'Relevant Acts and Provisions (${acts.length})',
style: const TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 12),
...acts.map(
(item) => Card(
color: Colors.white,
elevation: 1,
margin: const EdgeInsets.only(bottom: 12),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(14),
),
child: ExpansionTile(
leading: const Icon(
Icons.menu_book,
color: primaryColor,
),
title: Text(
item['act']!,
style: const TextStyle(
fontWeight: FontWeight.w600,
fontSize: 15,
),
),
subtitle: Padding(
padding: const EdgeInsets.only(top: 6),
child: Text(
item['sections']!,
style: const TextStyle(
color: primaryColor,
fontWeight: FontWeight.w500,
),
),
),
childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
children: [
Align(
alignment: Alignment.centerLeft,
child: Text(
item['summary']!,
style: const TextStyle(fontSize: 14, height: 1.5),
),
),
const SizedBox(height: 14),
SizedBox(
width: double.infinity,
child: OutlinedButton.icon(
onPressed: () => _openOfficialSource(context),
icon: const Icon(Icons.open_in_new),
label: const Text('Open Official India Code Portal'),
),
),
],
),
),
),
const SizedBox(height: 10),
Card(
color: const Color(0xFFEAF2F8),
child: const Padding(
padding: EdgeInsets.all(16),
child: Row(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Icon(Icons.info_outline, color: primaryColor),
SizedBox(width: 10),
Expanded(
child: Text(
'This is a simplified educational summary, not legal '
'advice. Laws may be amended and their application '
'depends on the facts. Confirm the current text and '
'commencement status on an official government source.',
style: TextStyle(fontSize: 12, height: 1.5),
),
),
],
),
),
),
],
),
);
}

Future<void> _openOfficialSource(BuildContext context) async {
final uri = Uri.parse(indiaCodeUrl);

try {
final opened = await launchUrl(
uri,
mode: LaunchMode.externalApplication,
);

if (!opened && context.mounted) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
'Could not open the portal. Visit www.indiacode.nic.in',
),
),
);
}
} catch (e) {
if (context.mounted) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
'Could not open the portal. Visit www.indiacode.nic.in',
),
),
);
}
}
}
}


// ------------------------------------------------------------------
// AI COMPLAINT & APPLICATION GENERATOR
// Requires Flask POST endpoint: /generate_complaint
// Expected JSON response: { "category": "...", "complaint": "...", "submission_guidance": "...", "official_url": "..." }
// ------------------------------------------------------------------

class ComplaintGeneratorScreen extends StatefulWidget {
const ComplaintGeneratorScreen({super.key});

@override
State<ComplaintGeneratorScreen> createState() =>
_ComplaintGeneratorScreenState();
}

class _ComplaintGeneratorScreenState extends State<ComplaintGeneratorScreen> {
// IMPORTANT: Change this IP to the same laptop IP used in assistant_screen.dart.
// Keep the Gemini API key on Flask, never in Flutter.
static const String generatorEndpoint =
'http://50.0.0.81:5000/generate_complaint';

final TextEditingController problemController = TextEditingController();
final TextEditingController nameController = TextEditingController();
final TextEditingController locationController = TextEditingController();

bool isLoading = false;
String? category;
String? complaint;
String? submissionGuidance;
String? officialUrl;

static const Color primaryColor = Color(0xFF174A70);

@override
void dispose() {
problemController.dispose();
nameController.dispose();
locationController.dispose();
super.dispose();
}

Future<void> _generateComplaint() async {
final problem = problemController.text.trim();
if (problem.isEmpty) {
_showMessage('Please describe your problem first.');
return;
}

setState(() {
isLoading = true;
category = null;
complaint = null;
submissionGuidance = null;
officialUrl = null;
});

try {
final response = await http
    .post(
Uri.parse(generatorEndpoint),
headers: {'Content-Type': 'application/json'},
body: jsonEncode({
'issue': problem,
'name': nameController.text.trim(),
'location': locationController.text.trim(),
}),
)
    .timeout(const Duration(seconds: 60));

final dynamic decoded = jsonDecode(response.body);
if (response.statusCode < 200 ||
response.statusCode >= 300 ||
decoded is! Map<String, dynamic>) {
final message = decoded is Map<String, dynamic>
? (decoded['error']?.toString() ?? 'Could not generate complaint.')
    : 'Unexpected response from the server.';
throw Exception('HTTP ${response.statusCode}: $message');
}

setState(() {
category = decoded['category']?.toString() ?? 'General';
complaint = decoded['complaint']?.toString() ??
decoded['application']?.toString() ??
decoded['draft']?.toString() ??
'';
submissionGuidance =
decoded['submission_guidance']?.toString() ??
decoded['guidance']?.toString() ??
'Please verify the appropriate authority and submission process '
'using an official government source.';
officialUrl = decoded['official_url']?.toString() ??
decoded['portal_url']?.toString() ??
'';
});

if ((complaint ?? '').isEmpty) {
throw Exception(
'The backend response did not contain a complaint draft. '
'Check the response fields in app.py.',
);
}
} catch (e) {
_showMessage(
'Could not generate the application. Check that Flask is running, '
'the laptop IP is correct, and /generate_complaint exists.\n$e',
);
} finally {
if (mounted) setState(() => isLoading = false);
}
}

void _showMessage(String message) {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(message), duration: const Duration(seconds: 5)),
);
}

Future<void> _copyComplaint() async {
final text = complaint;
if (text == null || text.isEmpty) return;
// Uses Flutter's Clipboard API without requiring another package.
await Clipboard.setData(ClipboardData(text: text));
_showMessage('Complaint copied. Review it before submitting.');
}

Future<void> _openOfficialUrl() async {
final url = (officialUrl ?? '').trim();
if (url.isEmpty) {
_showMessage(
'No official link was returned. Verify the correct authority '
'before submitting.',
);
return;
}
final uri = Uri.tryParse(url);
if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
_showMessage('The server returned an invalid web link.');
return;
}
try {
final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
if (!opened) _showMessage('Could not open the official link.');
} catch (_) {
_showMessage('Could not open the official link.');
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: const Color(0xFFF5F8FB),
body: ListView(
padding: const EdgeInsets.all(18),
children: [
Container(
padding: const EdgeInsets.all(20),
decoration: BoxDecoration(
color: primaryColor,
borderRadius: BorderRadius.circular(18),
),
child: const Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Icon(Icons.description, color: Colors.white, size: 38),
SizedBox(height: 12),
Text(
'AI Complaint Generator',
style: TextStyle(
color: Colors.white,
fontSize: 23,
fontWeight: FontWeight.bold,
),
),
SizedBox(height: 8),
Text(
'Describe your issue in your own words. NyayaMitra can '
'classify it and prepare a formal draft for you to review.',
style: TextStyle(color: Colors.white, height: 1.4),
),
],
),
),
const SizedBox(height: 18),
TextField(
controller: problemController,
minLines: 4,
maxLines: 7,
decoration: InputDecoration(
labelText: 'Describe your problem *',
hintText:
'Example: I paid for a product online, but it was never delivered.',
alignLabelWithHint: true,
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(14),
),
),
),
const SizedBox(height: 12),
TextField(
controller: nameController,
textCapitalization: TextCapitalization.words,
decoration: InputDecoration(
labelText: 'Your name (optional)',
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(14),
),
),
),
const SizedBox(height: 12),
TextField(
controller: locationController,
textCapitalization: TextCapitalization.words,
decoration: InputDecoration(
labelText: 'City / State (optional)',
hintText: 'e.g. Pune, Maharashtra',
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(14),
),
),
),
const SizedBox(height: 16),
FilledButton.icon(
onPressed: isLoading ? null : _generateComplaint,
icon: isLoading
? const SizedBox(
width: 18,
height: 18,
child: CircularProgressIndicator(
strokeWidth: 2,
color: Colors.white,
),
)
    : const Icon(Icons.auto_awesome),
label: Text(
isLoading ? 'Generating...' : 'Generate Application',
),
style: FilledButton.styleFrom(
backgroundColor: primaryColor,
padding: const EdgeInsets.symmetric(vertical: 15),
),
),
const SizedBox(height: 10),
const Text(
'Privacy tip: enter only details needed for the draft. '
'Review all facts and legal details before submitting. '
'NyayaMitra creates a draft; it does not file the complaint for you.',
style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4),
),
if (complaint != null) ...[
const SizedBox(height: 24),
const Text(
'Generated result',
style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
),
if ((category ?? '').isNotEmpty) ...[
const SizedBox(height: 10),
Chip(
avatar: const Icon(Icons.category, size: 18),
label: Text('Likely category: $category'),
),
],
const SizedBox(height: 10),
TextFormField(
key: ValueKey(complaint),
initialValue: complaint,
minLines: 10,
maxLines: null,
onChanged: (value) => complaint = value,
decoration: InputDecoration(
labelText: 'Review and edit your application',
alignLabelWithHint: true,
filled: true,
fillColor: Colors.white,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(14),
),
),
),
const SizedBox(height: 12),
SizedBox(
width: double.infinity,
child: OutlinedButton.icon(
onPressed: _copyComplaint,
icon: const Icon(Icons.copy),
label: const Text('Copy Application'),
),
),
if ((submissionGuidance ?? '').trim().isNotEmpty) ...[
const SizedBox(height: 16),
Card(
color: Colors.white,
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text(
'Where to submit',
style: TextStyle(
fontSize: 17,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 8),
Text(submissionGuidance!),
if ((officialUrl ?? '').trim().isNotEmpty) ...[
const SizedBox(height: 10),
TextButton.icon(
onPressed: _openOfficialUrl,
icon: const Icon(Icons.open_in_new),
label: const Text('Open official portal'),
),
],
],
),
),
),
],
],
],
),
);
}
}

