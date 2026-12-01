import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

import '../chat/chat_screen.dart';
import '../collection_points/collection_points_screen.dart';
import '../identification/identification_screen.dart';
import '../favorites/favorites_screen.dart';
import '../../services/api_service.dart';
import '../../services/favorite_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  AppPalette get _palette => context.appPalette;
  Color get _background => _palette.background;
  Color get _surface => _palette.surface;
  static const _cyan = AppColors.cyan;
  Color get _text => _palette.text;
  Color get _muted => _palette.muted;
  Color get _border => _palette.border;

  Color get _homeBackground => _palette.background;
  Color get _homeGreen => _palette.primaryForeground;
  Color get _homeText => _palette.text;
  Color get _homeMuted => _palette.muted;
  Color get _homeBorder => _palette.border;
  Color get _homeCard => _palette.card;
  Color get _homeCardAccent => _palette.cardAccent;

  int _currentIndex = 0;
  Key _favoritesKey = UniqueKey();
  Key _identificationKey = UniqueKey();
  String? _initialMaterialQuery;
  late final AnimationController _pageTransitionController;
  late final Animation<double> _pageFade;
  late final Animation<Offset> _pageSlide;

  static const List<_DailyFact> _dailyFacts = [
    _DailyFact(title: 'Separe antes de descartar', text: 'Manter recicláveis separados dos rejeitos ajuda a reduzir a contaminação dos materiais.', icon: Icons.recycling_rounded),
    _DailyFact(title: 'Atenção às pilhas', text: 'Pilhas e baterias precisam de pontos de recebimento específicos. Não descarte no lixo comum.', icon: Icons.battery_charging_full_rounded),
    _DailyFact(title: 'Embalagens limpas', text: 'Retirar restos de alimentos e líquidos das embalagens facilita a triagem dos recicláveis.', icon: Icons.local_drink_outlined),
    _DailyFact(title: 'Óleo de cozinha', text: 'O óleo usado não deve ser despejado na pia. Armazene-o em uma garrafa fechada e procure um ponto de coleta.', icon: Icons.water_drop_outlined),
    _DailyFact(title: 'Papel e papelão', text: 'Papelão seco e sem excesso de resíduos é mais adequado para encaminhamento à reciclagem.', icon: Icons.inventory_2_outlined),
    _DailyFact(title: 'Descarte de vidro', text: 'Envolva cacos de vidro em papel resistente ou coloque-os em embalagem rígida identificada antes do descarte.', icon: Icons.wine_bar_outlined),
    _DailyFact(title: 'Lâmpadas precisam de cuidado', text: 'Lâmpadas fluorescentes e outras com componentes especiais devem ser levadas a pontos de recebimento apropriados.', icon: Icons.lightbulb_outline_rounded),
    _DailyFact(title: 'Eletrônicos não vão ao lixo comum', text: 'Celulares, cabos e pequenos aparelhos podem conter materiais que exigem logística reversa.', icon: Icons.devices_other_rounded),
    _DailyFact(title: 'Reutilizar também ajuda', text: 'Antes de descartar um objeto em bom estado, considere se ele pode ser reutilizado ou doado.', icon: Icons.volunteer_activism_outlined),
    _DailyFact(title: 'Evite misturar recicláveis', text: 'Separar papel, plástico, metal e vidro facilita a triagem e o encaminhamento dos materiais.', icon: Icons.category_outlined),
    _DailyFact(title: 'Medicamentos têm coleta própria', text: 'Medicamentos vencidos ou sem uso devem ser entregues em pontos de coleta específicos, como farmácias participantes.', icon: Icons.medication_outlined),
    _DailyFact(title: 'Pneus têm destinação própria', text: 'Pneus usados devem ser encaminhados a locais de recebimento adequados, nunca abandonados em terrenos ou vias públicas.', icon: Icons.tire_repair_rounded),
    _DailyFact(title: 'Confira antes de levar', text: 'Os pontos de coleta podem aceitar materiais diferentes. Consulte as informações do local antes de se deslocar.', icon: Icons.location_on_outlined),
    _DailyFact(title: 'Cuide dos resíduos cortantes', text: 'Agulhas e objetos perfurocortantes exigem acondicionamento seguro e orientação de descarte específica.', icon: Icons.warning_amber_rounded),
    _DailyFact(title: 'Compostagem reduz resíduos', text: 'Restos de frutas, verduras e borra de café podem ser aproveitados em sistemas de compostagem adequados.', icon: Icons.grass_rounded),
  ];

  late final _DailyFact _dailyFact;
  late Future<_HomeStats> _homeStats;

  @override
  void initState() {
    super.initState();
    _pageTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 1,
    );
    final pageCurve = CurvedAnimation(
      parent: _pageTransitionController,
      curve: Curves.easeOutCubic,
    );
    _pageFade = pageCurve;
    _pageSlide = Tween<Offset>(
      begin: const Offset(0.025, 0),
      end: Offset.zero,
    ).animate(pageCurve);
    _dailyFact = _dailyFacts[Random().nextInt(_dailyFacts.length)];
    _homeStats = _loadHomeStats();
  }

  Future<_HomeStats> _loadHomeStats() async {
    final results = await Future.wait([
      ApiService.getCollectionPoints(),
      ApiService.getWasteTypes(),
      FavoriteService.getAll(),
    ]);
    final points = results[0] as List;
    final materials = results[1] as List;
    final favorites = (results[2] as List)
        .where((item) => item is Map && item['type'] == 'point')
        .length;
    return _HomeStats(
      collectionPoints: points.length,
      materials: materials.length,
      favorites: favorites,
    );
  }

  void _showPage(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
      if (index == 4) _favoritesKey = UniqueKey();
      if (index == 0) _homeStats = _loadHomeStats();
    });
    _pageTransitionController.forward(from: 0);
  }

  void _openChat() => _showPage(1);

  void _openIdentification([String? material]) {
    _initialMaterialQuery = material;
    _identificationKey = UniqueKey();
    _showPage(2);
  }

  void _onNavigation(int index) => _showPage(index);

  @override
  void dispose() {
    _pageTransitionController.dispose();
    super.dispose();
  }

  Widget _buildHomeContent() {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(15, 14, 15, 17),
                    decoration: BoxDecoration(
                      color: _homeCard,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(color: _homeBorder),
                    ),
                    child: Column(
                      children: [
                        _buildHeader(),
                        SizedBox(height: 13),
                        _buildStatsCard(),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Materiais',
                        style: TextStyle(color: _homeText, fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      TextButton(
                        onPressed: () => _openIdentification(),
                        style: TextButton.styleFrom(
                          foregroundColor: _homeGreen,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(40, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text('Ver todos'),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  _buildMaterialShortcuts(),
                  SizedBox(height: 24),
                  _buildDailyFactCard(),
                  SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return FutureBuilder<_HomeStats>(
      future: _homeStats,
      builder: (context, snapshot) {
        final stats = snapshot.data;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: _homeCard,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: _StatItem(
                  icon: Icons.location_on_outlined,
                  value: stats?.collectionPoints.toString() ?? '—',
                  label: 'pontos cadastrados',
                  dark: true,
                ),
              ),
              Container(width: 1, height: 42, color: const Color(0x6655A982)),
              Expanded(
                child: _StatItem(
                  icon: Icons.category_outlined,
                  value: stats?.materials.toString() ?? '—',
                  label: 'materiais',
                  dark: true,
                ),
              ),
              Container(width: 1, height: 42, color: const Color(0x6655A982)),
              Expanded(
                child: _StatItem(
                  icon: Icons.favorite_border_rounded,
                  value: stats?.favorites.toString() ?? '—',
                  label: 'favoritos',
                  dark: true,
                ),
              ),
            ],
          ),
        );
      },
    );
  }


  String _greetingForCurrentTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bom dia, ';
    if (hour < 18) return 'Boa tarde, ';
    return 'Boa noite, ';
  }

  Widget _buildHeader() {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(17),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: _homeCardAccent,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: _openChat,
                borderRadius: BorderRadius.circular(15),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _homeCard.withValues(alpha: 0.35),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFF164B40),
                          size: 25,
                        ),
                      ),
                      SizedBox(width: 11),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              color: _homeGreen,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.2,
                            ),
                            children: [
                              TextSpan(text: _greetingForCurrentTime()),
                              TextSpan(
                                text: 'Kauan!',
                                style: TextStyle(
                                  color: _homeGreen,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: _homeGreen,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutScreen() {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _text,
        elevation: 0,
        title: const Text(
          'Sobre',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: _homeCard,
                borderRadius: BorderRadius.circular(23),
                border: Border.all(color: _homeBorder),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -27,
                    top: -38,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _homeGreen.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: -18,
                    child: Icon(
                      Icons.eco_rounded,
                      size: 112,
                      color: _homeGreen.withValues(alpha: 0.09),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: _homeCardAccent,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: _homeBorder),
                              ),
                              child: Icon(
                                Icons.eco_rounded,
                                color: _homeGreen,
                                size: 31,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'DESCARTE INTELIGENTE',
                                    style: TextStyle(
                                      color: _homeGreen,
                                      fontSize: 9,
                                      letterSpacing: 1.05,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Sobre o projeto',
                                    style: TextStyle(
                                      color: _text,
                                      fontSize: 19,
                                      letterSpacing: -0.45,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 17),
                        Container(height: 1, color: _homeBorder),
                        const SizedBox(height: 14),
                        Text(
                          'Tecnologia e sustentabilidade para orientar o descarte correto de resíduos.',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 12,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              color: _homeGreen,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'SÃO CARLOS - SP',
                              style: TextStyle(
                                color: _homeGreen,
                                fontSize: 9.5,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'INFORMAÇÕES DO APP',
                              style: TextStyle(
                                color: _muted,
                                fontSize: 8,
                                letterSpacing: 0.65,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            _buildAboutGroupTitle('PROJETO'),
            _buildAboutSettingsGroup([
              _buildAboutExpansion(
                icon: Icons.info_outline_rounded,
                title: 'Sobre o aplicativo',
                subtitle: 'Objetivo e proposta',
                accent: _homeGreen,
                children: [
                  _buildAboutInfoBox(
                    'O Descarte Inteligente foi desenvolvido para auxiliar a população de São Carlos na identificação de resíduos, na orientação sobre o descarte correto e na localização de pontos de coleta.',
                  ),
                ],
              ),
              _buildAboutExpansion(
                icon: Icons.account_tree_outlined,
                title: 'Como funciona',
                subtitle: 'Da identificação ao descarte',
                accent: _cyan,
                children: [
                  _buildAboutDetailBox(
                    icon: Icons.search_rounded,
                    title: '1. Identifique',
                    description: 'Pesquise o material que deseja descartar.',
                    accent: _cyan,
                  ),
                  _buildAboutDetailBox(
                    icon: Icons.auto_awesome_rounded,
                    title: '2. Receba orientação',
                    description: 'Consulte as recomendações para separar e descartar o resíduo.',
                    accent: _homeGreen,
                  ),
                  _buildAboutDetailBox(
                    icon: Icons.location_on_outlined,
                    title: '3. Encontre um ponto',
                    description: 'Veja os locais de coleta cadastrados no mapa.',
                    accent: const Color(0xFFB8A0FF),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 22),
            _buildAboutGroupTitle('RECURSOS'),
            _buildAboutSettingsGroup([
              _buildAboutExpansion(
                icon: Icons.search_rounded,
                title: 'Identificação de resíduos',
                subtitle: 'Consulta de materiais e orientações',
                accent: _cyan,
                children: [
                  _buildAboutInfoBox(
                    'Consulte os materiais disponíveis, confira sua categoria e veja orientações para o preparo e a destinação adequada.',
                  ),
                ],
              ),
              _buildAboutExpansion(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Assistente ecológico',
                subtitle: 'Dúvidas sobre descarte',
                accent: _homeGreen,
                children: [
                  _buildAboutInfoBox(
                    'O assistente utiliza inteligência artificial para responder dúvidas sobre resíduos e orientar o descarte com base nas informações disponíveis no sistema.',
                  ),
                ],
              ),
              _buildAboutExpansion(
                icon: Icons.map_outlined,
                title: 'Pontos de coleta',
                subtitle: 'Mapa e localização',
                accent: const Color(0xFFB8A0FF),
                children: [
                  _buildAboutInfoBox(
                    'Consulte os pontos de coleta cadastrados e suas informações. A disponibilidade de recebimento pode variar conforme o local e o tipo de material.',
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 22),
            _buildAboutGroupTitle('TECNOLOGIAS'),
            _buildAboutSettingsGroup([
              _buildAboutExpansion(
                icon: Icons.phone_android_rounded,
                title: 'Aplicativo mobile',
                subtitle: 'Flutter e Dart',
                accent: _cyan,
                children: [
                  _buildAboutTechnologyBox(
                    'Flutter',
                    'Framework utilizado na construção da interface do aplicativo.',
                    Icons.flutter_dash_rounded,
                  ),
                  _buildAboutTechnologyBox(
                    'Dart',
                    'Linguagem de programação utilizada no desenvolvimento mobile.',
                    Icons.code_rounded,
                  ),
                ],
              ),
              _buildAboutExpansion(
                icon: Icons.dns_outlined,
                title: 'Backend e dados',
                subtitle: 'Python, FastAPI e PostgreSQL',
                accent: _homeGreen,
                children: [
                  _buildAboutTechnologyBox(
                    'Python',
                    'Linguagem utilizada na implementação dos serviços do backend e recursos de IA.',
                    Icons.code_rounded,
                  ),
                  _buildAboutTechnologyBox(
                    'FastAPI',
                    'Framework utilizado para disponibilizar a API e integrar o aplicativo aos serviços.',
                    Icons.api_rounded,
                  ),
                  _buildAboutTechnologyBox(
                    'PostgreSQL',
                    'Banco de dados relacional utilizado para armazenar os materiais e pontos de coleta.',
                    Icons.storage_rounded,
                  ),
                ],
              ),
              _buildAboutExpansion(
                icon: Icons.psychology_outlined,
                title: 'Inteligência artificial',
                subtitle: 'Assistente e orientação',
                accent: const Color(0xFFB8A0FF),
                children: [
                  _buildAboutTechnologyBox(
                    'IA generativa',
                    'Utilizada no assistente para interpretar perguntas e elaborar orientações sobre descarte.',
                    Icons.auto_awesome_rounded,
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 22),
            _buildAboutGroupTitle('INFORMAÇÕES'),
            _buildAboutSettingsGroup([
              _buildAboutExpansion(
                icon: Icons.location_city_outlined,
                title: 'Área de abrangência',
                subtitle: 'São Carlos - São Paulo',
                accent: _homeGreen,
                children: [
                  _buildAboutInfoBox(
                    'O projeto tem como foco auxiliar a população de São Carlos - SP. Os pontos apresentados são aqueles cadastrados na base de dados do aplicativo.',
                  ),
                ],
              ),
              _buildAboutExpansion(
                icon: Icons.verified_outlined,
                title: 'Observações',
                subtitle: 'Sobre os dados apresentados',
                accent: _cyan,
                children: [
                  _buildAboutInfoBox(
                    'As informações sobre os pontos de coleta dependem dos dados cadastrados. Antes de se deslocar, confirme se o estabelecimento recebe o material desejado.',
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 25),
            Center(
              child: Column(
                children: [
                  Icon(Icons.eco_rounded, color: _homeGreen, size: 22),
                  const SizedBox(height: 7),
                  Text(
                    'Descarte Inteligente',
                    style: TextStyle(
                      color: _text,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pequenas atitudes fazem a diferença.',
                    style: TextStyle(color: _muted, fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutGroupTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 3, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: _muted,
          fontSize: 10,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildAboutSettingsGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildAboutExpansion({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accent,
    required List<Widget> children,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        splashColor: accent.withValues(alpha: 0.06),
        highlightColor: Colors.transparent,
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        childrenPadding: const EdgeInsets.fromLTRB(13, 0, 13, 13),
        leading: Container(
          width: 37,
          height: 37,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: _text,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: _muted, fontSize: 10.5),
        ),
        iconColor: _muted,
        collapsedIconColor: _muted,
        children: children,
      ),
    );
  }

  Widget _buildAboutInfoBox(String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _homeCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _homeBorder),
      ),
      child: Text(
        description,
        style: TextStyle(color: _muted, fontSize: 11.5, height: 1.55),
      ),
    );
  }

  Widget _buildAboutDetailBox({
    required IconData icon,
    required String title,
    required String description,
    required Color accent,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 7),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _homeCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _homeBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: _text, fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(color: _muted, fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutTechnologyBox(
    String name,
    String description,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: _homeCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _homeBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _homeCardAccent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _homeGreen, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(color: _text, fontSize: 11.5, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(color: _muted, fontSize: 10.5, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(int index, Widget page) {
    final isCurrent = index == _currentIndex;
    return Offstage(
      offstage: !isCurrent,
      child: TickerMode(
        enabled: isCurrent,
        child: FadeTransition(
          opacity: _pageFade,
          child: SlideTransition(
            position: _pageSlide,
            child: page,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _homeBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildPage(0, _buildHomeContent()),
          _buildPage(1, const ChatScreen()),
          _buildPage(
            2,
            IdentificationScreen(
              key: _identificationKey,
              initialQuery: _initialMaterialQuery,
            ),
          ),
          _buildPage(3, const CollectionPointsScreen()),
          _buildPage(4, FavoritesScreen(key: _favoritesKey)),
          _buildPage(5, _buildAboutScreen()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 62,
        backgroundColor: _palette.navigationBackground,
        indicatorColor: _palette.cardAccent,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: _palette.navigationForeground,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
          );
        }),
        selectedIndex: _currentIndex,
        onDestinationSelected: _onNavigation,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_rounded),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'Buscar',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on_rounded),
            label: 'Pontos',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favoritos',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded),
            label: 'Sobre',
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialShortcuts() {
    const materials = <_MaterialShortcut>[
      _MaterialShortcut('Plástico', Icons.local_drink_outlined, 'plástico'),
      _MaterialShortcut('Vidro', Icons.wine_bar_outlined, 'vidro'),
      _MaterialShortcut('Papel', Icons.description_outlined, 'papel'),
      _MaterialShortcut('Metal', Icons.settings_outlined, 'metal'),
      _MaterialShortcut('Pilhas', Icons.battery_full_rounded, 'pilha'),
      _MaterialShortcut('Eletrônicos', Icons.devices_other_rounded, 'eletrônico'),
      _MaterialShortcut('Óleo', Icons.water_drop_outlined, 'óleo'),
      _MaterialShortcut('Papelão', Icons.inventory_2_outlined, 'papelão'),
    ];

    return SizedBox(
      height: 142,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: materials.length,
        separatorBuilder: (_, _) => SizedBox(width: 11),
        itemBuilder: (context, index) {
          final material = materials[index];
          return SizedBox(
            width: 112,
            child: Material(
              color: _homeCard,
              borderRadius: BorderRadius.circular(17),
              child: InkWell(
                onTap: () => _openIdentification(material.query),
                borderRadius: BorderRadius.circular(17),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 13, 10, 11),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: const Color(0x6655A982)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: _homeCardAccent,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(material.icon, color: _homeGreen, size: 29),
                      ),
                      SizedBox(height: 11),
                      Text(
                        material.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _homeText, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyFactCard() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _homeCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _homeBorder),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -24,
            child: Icon(Icons.eco_rounded, size: 142, color: _homeGreen.withValues(alpha: 0.06)),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _homeCardAccent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.lightbulb_outline_rounded, color: _homeGreen, size: 14),
                          SizedBox(width: 6),
                          Text('VOCÊ SABIA?', style: TextStyle(color: _homeGreen, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        ],
                      ),
                    ),
                    Spacer(),
                    Icon(_dailyFact.icon, color: _homeGreen, size: 23),
                  ],
                ),
                SizedBox(height: 17),
                Text(
                  _dailyFact.title,
                  style: TextStyle(color: _homeText, fontSize: 19, height: 1.15, fontWeight: FontWeight.w900, letterSpacing: -0.35),
                ),
                SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 290),
                  child: Text(
                    _dailyFact.text,
                    style: TextStyle(color: _homeMuted, fontSize: 12.5, height: 1.5),
                  ),
                ),
                SizedBox(height: 15),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

class _HomeStats {
  final int collectionPoints;
  final int materials;
  final int favorites;

  const _HomeStats({
    required this.collectionPoints,
    required this.materials,
    required this.favorites,
  });
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool dark;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final foreground = palette.text;
    final secondary = palette.muted;
    return Column(
      children: [
        Icon(icon, color: palette.primaryForeground, size: 18),
        SizedBox(height: 7),
        Text(
          value,
          style: TextStyle(color: foreground, fontSize: 19, fontWeight: FontWeight.w900, height: 1),
        ),
        SizedBox(height: 5),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(color: secondary, fontSize: 9.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _DailyFact {
  final String title;
  final String text;
  final IconData icon;
  const _DailyFact({required this.title, required this.text, required this.icon});
}

class _MaterialShortcut {
  final String label;
  final IconData icon;
  final String query;
  const _MaterialShortcut(this.label, this.icon, this.query);
}
