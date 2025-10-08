import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

class GuideScreen extends StatefulWidget {  

  const GuideScreen({super.key,  });

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final List<bool> _expandedSections = List.generate(17, (_) => false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
    
    
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Introduction Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ما هو رقم الهوية السيارة (VIN)؟',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'رقم الهوية السيارة هو رمز فريد مكون من 17 حرف ورقم يحدد كل سيارة بشكل فريد في العالم. يحتوي على معلومات مهمة عن السيارة مثل المصنع والموديل والسنة.',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // VIN Structure Header
            Text(
              'تركيبة رقم الهوية',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'يتم تقسيم رقم الهوية إلى 3 أقسام رئيسية:'
            ),
            const SizedBox(height: 16),

            // VIN Example
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'مثال على رقم هوية:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '1H G B H 4 1 1 X M N 4 0 0 0 0 0 1',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Expandable Sections for each position
            ..._buildVinSections(),

            const SizedBox(height: 24),

            // Tips Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نصائح مهمة',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildTipItem(
                      icon: Icons.location_on,
                      title: 'مكان العثور على رقم الهوية',
                      description: 'يوجد عادة على لوحة القيادة أو باب السائق أو تحت غطاء المحرك',
                    ),
                    const SizedBox(height: 12),
                    _buildTipItem(
                      icon: Icons.visibility,
                      title: 'كيفية القراءة',
                      description: 'تأكد من نظافة الرقم وإضاءة جيدة. تجنب الأخطاء في الحروف المشابهة',
                    ),
                    const SizedBox(height: 12),
                    _buildTipItem(
                      icon: Icons.camera_alt,
                      title: 'استخدام الكاميرا',
                      description: 'استخدم تطبيقنا لمسح الرقم ضوئياً للحصول على نتائج دقيقة',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildVinSections() {
    final sections = [
      {
        'title': 'الأحرف 1-3: رمز المصنع (WMI)',
        'description': 'تحدد الشركة المصنعة والدولة',
        'example': '1HG = Honda (اليابان)',
        'positions': '1-3',
      },
      {
        'title': 'الأحرف 4-8: وصف السيارة (VDS)',
        'description': 'تحدد الموديل والنوع والخيارات',
        'example': 'B411X = Civic EX',
        'positions': '4-8',
      },
      {
        'title': 'الحرف 9: رقم التحقق (Check Digit)',
        'description': 'رقم محسوب للتحقق من صحة الرقم',
        'example': 'M = محسوب رياضياً',
        'positions': '9',
      },
      {
        'title': 'الحرف 10: سنة الصنع (Model Year)',
        'description': 'سنة تصنيع السيارة',
        'example': 'N = 2022',
        'positions': '10',
      },
      {
        'title': 'الحرف 11: مصنع التجميع (Plant Code)',
        'description': 'مكان تجميع السيارة',
        'example': '4 = مصنع في الولايات المتحدة',
        'positions': '11',
      },
      {
        'title': 'الأحرف 12-17: رقم التسلسل (Serial Number)',
        'description': 'رقم فريد لكل سيارة',
        'example': '000001 = أول سيارة من هذا النوع',
        'positions': '12-17',
      },
    ];

    return sections.asMap().entries.map((entry) {
      final index = entry.key;
      final section = entry.value;

      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ExpansionTile(
          title: Text(
            section['title'] as String,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('المواضع: ${section['positions']}'),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section['description'] as String),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'مثال: ${section['example']}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildTipItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
