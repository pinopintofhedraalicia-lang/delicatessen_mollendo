import 'package:flutter/material.dart';

void main() {
  runApp(const DelicatessenApp());
}

class DelicatessenApp extends StatelessWidget {
  const DelicatessenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Delicatessen - Bocaditos y Tortas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFAF4EE),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A2511),
          primary: const Color(0xFF4A2511),
          secondary: const Color(0xFFB86246),
        ),
        useMaterial3: true,
      ),
      home: const PedidosPage(),
    );
  }
}

class ProductoPedido {
  final String nombre;
  final String descripcion;
  final String categoria;
  final double precio;
  final bool esTorta;
  final List<String> saboresDisponibles;
  final Set<String> saboresElegidos;
  int cantidad;

  ProductoPedido({
    required this.nombre,
    required this.descripcion,
    required this.categoria,
    required this.precio,
    this.esTorta = false,
    this.saboresDisponibles = const [],
    Set<String>? saboresElegidos,
    this.cantidad = 0,
  }) : saboresElegidos = saboresElegidos ?? {};
}

class PedidosPage extends StatefulWidget {
  const PedidosPage({super.key});

  @override
  State<PedidosPage> createState() => _PedidosPageState();
}

class _PedidosPageState extends State<PedidosPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _googleEmailController = TextEditingController();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _alergiasController = TextEditingController();

  // Control de la pestaña actual
  String _pestanaActual = 'Inicio';

  final List<String> _menuPrincipal = [
    'Inicio',
    'Carta',
    'Sobre Nosotros',
  ];

  // Filtro de subcategorías en la Carta
  String _categoriaSeleccionada = 'Todos';
  final List<String> _subCategoriasMenu = [
    'Todos',
    'Bocaditos Salados',
    'Bocaditos Dulces',
    'Tortas',
    'Bebidas',
  ];

  late final List<ProductoPedido> _bocaditos;
  late final List<ProductoPedido> _tortas;
  late final List<ProductoPedido> _bebidas;

  @override
  void initState() {
    super.initState();

    _bocaditos = [
      ProductoPedido(nombre: 'Petipanes de Pollo (x12)', descripcion: 'Suaves pancitos artesanales rellenos con crema de pollo deshilachado.', categoria: 'Salados', precio: 22.00),
      ProductoPedido(nombre: 'Tequeños de Queso y Salchicha (x12)', descripcion: 'Crocantes rollitos rellenos de queso fresco y salchicha frankfurter.', categoria: 'Salados', precio: 24.00),
      ProductoPedido(nombre: 'Mini Empanadas (x12)', descripcion: 'Masa dorada al horno con relleno jugoso tradicional.', categoria: 'Salados', precio: 24.00, saboresDisponibles: ['Carne', 'Pollo', 'Queso y Jamón']),
      ProductoPedido(nombre: 'Mini Brownies (x12)', descripcion: 'Intensos cuadraditos húmedos de cacao con textura fudgy.', categoria: 'Dulces', precio: 22.00, saboresDisponibles: ['Clásico con Pecanas', 'Oreo', 'Fudge']),
      ProductoPedido(nombre: 'Chocotejas Artesanales (x12)', descripcion: 'Cobertura de chocolate fino.', categoria: 'Dulces', precio: 28.00, saboresDisponibles: ['Pistacho', 'Pie de limón', 'Nutella crunch', 'Caramelo']),
      ProductoPedido(nombre: 'Alfajores de Maicena (x12)', descripcion: 'Galletas que se deshacen en la boca con manjar blanco.', categoria: 'Dulces', precio: 18.00),
    ];

    _tortas = [
      ProductoPedido(nombre: 'Torta Mediana (12 - 15 porciones)', descripcion: 'Bizcocho artesanal decorado para celebración.', categoria: 'Tortas', precio: 75.00, esTorta: true, saboresDisponibles: ['Chocolate', 'Tres Leches', 'Red Velvet', 'Vainilla']),
      ProductoPedido(nombre: 'Mini Torta Personal (4 - 6 porciones)', descripcion: 'Detalle especial con dedicatoria personalizada.', categoria: 'Tortas', precio: 38.00, esTorta: true, saboresDisponibles: ['Chocolate', 'Vainilla', 'Red Velvet']),
    ];

    _bebidas = [
      ProductoPedido(nombre: 'Limonada Rosa', descripcion: 'Una dulce y deliciosa limonada con extracto de fresa incluida.', categoria: 'Bebidas', precio: 20.00),
      ProductoPedido(nombre: 'Chicha Morada', descripcion: 'Bebida refrescante y sin alcohol originaria del Perú, elaborada hirviendo maíz morado con frutas y especias, y servida bien fría.', categoria: 'Bebidas', precio: 15.00),
      ProductoPedido(nombre: 'Limonada', descripcion: 'Una bebida entre un delicioso dulce y el ácido del limón.', categoria: 'Bebidas', precio: 15.00),
    ];
  }

  List<ProductoPedido> get _todosLosProductos => [..._bocaditos, ..._tortas, ..._bebidas];

  List<ProductoPedido> get _productosFiltrados {
    if (_categoriaSeleccionada == 'Todos') return _todosLosProductos;
    if (_categoriaSeleccionada == 'Tortas') return _tortas;
    if (_categoriaSeleccionada == 'Bocaditos Salados') return _bocaditos.where((p) => p.categoria == 'Salados').toList();
    if (_categoriaSeleccionada == 'Bocaditos Dulces') return _bocaditos.where((p) => p.categoria == 'Dulces').toList();
    if (_categoriaSeleccionada == 'Bebidas') return _bebidas;
    return _todosLosProductos;
  }

  double get _totalPedido {
    return _todosLosProductos.fold(0.0, (suma, item) => suma + (item.precio * item.cantidad));
  }

  int get _cantidadTotalCarrito {
    return _todosLosProductos.fold(0, (suma, item) => suma + item.cantidad);
  }

  void _mostrarResumenPedido() {
    final seleccionados = _todosLosProductos.where((item) => item.cantidad > 0).toList();

    if (seleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tu carrito está vacío'), backgroundColor: Color(0xFFB86246)),
      );
      return;
    }

    if (_nombreController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ve a la pestaña "Inicio" y llena tus datos primero.'), backgroundColor: Colors.redAccent),
      );
      setState(() => _pestanaActual = 'Inicio');
      return;
    }

    for (var item in seleccionados) {
      if (item.saboresDisponibles.isNotEmpty && item.saboresElegidos.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Por favor, elige un sabor para: ${item.nombre}'), backgroundColor: Colors.redAccent),
        );
        return;
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFAF4EE),
        title: const Text('Resumen de tu Pedido', style: TextStyle(color: Color(0xFF4A2511))),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Cliente: ${_nombreController.text}'),
              Text('Correo: ${_googleEmailController.text}'),
              if (_alergiasController.text.isNotEmpty) Text('Alergias: ${_alergiasController.text}'),
              const Divider(),
              ...seleccionados.map((item) {
                String saboresStr = item.saboresElegidos.isNotEmpty ? ' (${item.saboresElegidos.join(", ")})' : '';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('${item.cantidad}x ${item.nombre}$saboresStr - S/ ${(item.precio * item.cantidad).toStringAsFixed(2)}'),
                );
              }),
              const Divider(),
              Text('TOTAL: S/ ${_totalPedido.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFFB86246))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A2511)),
            onPressed: () {
              setState(() {
                for (var item in _todosLosProductos) {
                  item.cantidad = 0;
                  item.saboresElegidos.clear();
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('¡Pedido Confirmado!'), backgroundColor: Colors.green),
              );
            },
            child: const Text('Confirmar Pedido', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esPantallaPequena = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF4EE),
        elevation: 0,
        title: Image.asset(
          'assets/logo.png',
          height: 45,
          errorBuilder: (c, e, s) => const Text('Delicatessen', style: TextStyle(color: Color(0xFF4A2511), fontWeight: FontWeight.bold)),
        ),
        actions: [
          if (esPantallaPequena)
            PopupMenuButton<String>(
              icon: const Icon(Icons.menu, color: Color(0xFF4A2511)),
              onSelected: (val) => setState(() => _pestanaActual = val),
              itemBuilder: (context) => _menuPrincipal.map((cat) {
                return PopupMenuItem(value: cat, child: Text(cat));
              }).toList(),
            )
          else
            ..._menuPrincipal.map((cat) {
              return TextButton(
                onPressed: () => setState(() => _pestanaActual = cat),
                child: Text(
                  cat.toUpperCase(),
                  style: TextStyle(
                    color: _pestanaActual == cat ? const Color(0xFFB86246) : const Color(0xFF4A2511),
                    fontWeight: _pestanaActual == cat ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            }),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF4A2511)),
                onPressed: _mostrarResumenPedido,
              ),
              if (_cantidadTotalCarrito > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Color(0xFFB86246), shape: BoxShape.circle),
                    child: Text('$_cantidadTotalCarrito', style: const TextStyle(color: Colors.white, fontSize: 10)),
                  ),
                )
            ],
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _buildCuerpoPrincipal(),
    );
  }

  Widget _buildCuerpoPrincipal() {
    if (_pestanaActual == 'Inicio') return _buildPantallaInicio();
    if (_pestanaActual == 'Carta') return _buildPantallaCarta();
    if (_pestanaActual == 'Sobre Nosotros') return _buildPantallaNosotros();
    return _buildPantallaInicio();
  }

  // --- PANTALLA 1: INICIO ---
  Widget _buildPantallaInicio() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.storefront, size: 80, color: Color(0xFFB86246)),
              const SizedBox(height: 16),
              const Text(
                'Bienvenido a Delicatessen',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF4A2511)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Por favor, ingresa tus datos para comenzar tu pedido.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nombreController,
                      decoration: _inputDecoration(label: 'Nombre y Apellido', icono: Icons.person),
                      validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _googleEmailController,
                      decoration: _inputDecoration(label: 'Correo Google', icono: Icons.email),
                      validator: (v) {
                        if (v == null || v.isEmpty || !v.contains('@')) return 'Correo inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _alergiasController,
                      decoration: _inputDecoration(label: 'Alergias (opcional)', icono: Icons.health_and_safety),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A2511),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            setState(() => _pestanaActual = 'Carta');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Datos guardados. ¡Ahora elige tus productos!'), backgroundColor: Colors.green),
                            );
                          }
                        },
                        child: const Text('Ir a la Carta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- PANTALLA 2: CARTA ---
  Widget _buildPantallaCarta() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF4A2511),
              image: DecorationImage(image: AssetImage('assets/banner.jpg'), fit: BoxFit.cover),
            ),
            child: Container(
              color: Colors.black.withOpacity(0.4),
              child: const Center(
                child: Text(
                  'Nuestra Carta',
                  style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, fontFamily: 'Georgia'),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: _subCategoriasMenu.map((cat) {
                final isSelected = _categoriaSeleccionada == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: const Color(0xFF4A2511),
                    labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF4A2511)),
                    onSelected: (val) => setState(() => _categoriaSeleccionada = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_productosFiltrados.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(child: Text('No hay productos en esta categoría aún.', style: TextStyle(color: Colors.grey))),
                  )
                else
                  ..._productosFiltrados.map(_buildProductoTarjeta),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // --- PANTALLA 3: SOBRE NOSOTROS ---
  Widget _buildPantallaNosotros() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.favorite, size: 80, color: Color(0xFFB86246)),
              const SizedBox(height: 16),
              const Text(
                'Sobre Nosotros',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF4A2511)),
              ),
              const SizedBox(height: 24),
              const Text(
                'En Delicatessen, creemos que los momentos más especiales de la vida se celebran alrededor de una buena mesa. Somos una tienda artesanal dedicada a la creación de bocaditos dulces y salados, diseñados para transformar cualquier reunión, evento o antojo cotidiano en una experiencia inolvidable.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              const Text(
                'Nacimos con una misión clara: combinar recetas tradicionales con un toque moderno y creativo, utilizando siempre ingredientes frescos y de la más alta calidad. Cada pieza que sale de nuestra cocina —desde nuestros bocaditos salados crujientes hasta nuestros postres en miniatura— es elaborada a mano con dedicación, cuidando tanto el sabor como la presentación.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ya sea para un cumpleaños, un evento corporativo, una boda o simplemente para darte un gusto en casa, en Delicatessen nos encargamos de llevar hasta tu mesa variedad, frescura y ese detalle gourmet que marca la diferencia.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- TARJETA DE PRODUCTO ---
  Widget _buildProductoTarjeta(ProductoPedido item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5D5C8)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF4A2511))),
                const SizedBox(height: 4),
                Text(item.descripcion, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 8),
                Text('S/ ${item.precio.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFFB86246), fontWeight: FontWeight.bold, fontSize: 15)),
                if (item.saboresDisponibles.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: item.saboresDisponibles.map((sabor) {
                      final marcado = item.saboresElegidos.contains(sabor);
                      return FilterChip(
                        label: Text(sabor, style: TextStyle(fontSize: 11, color: marcado ? Colors.white : const Color(0xFF4A2511))),
                        selected: marcado,
                        selectedColor: const Color(0xFF4A2511),
                        backgroundColor: const Color(0xFFFAF4EE),
                        onSelected: (val) => setState(() {
                          if (val) {
                            item.saboresElegidos.add(sabor);
                            if (item.cantidad == 0) item.cantidad = 1;
                          } else {
                            item.saboresElegidos.remove(sabor);
                            if (item.saboresElegidos.isEmpty) item.cantidad = 0;
                          }
                        }),
                      );
                    }).toList(),
                  )
                ]
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: item.cantidad > 0 ? () => setState(() => item.cantidad--) : null,
                icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF4A2511)),
              ),
              Text('${item.cantidad}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(
                onPressed: () => setState(() => item.cantidad++),
                icon: const Icon(Icons.add_circle, color: Color(0xFFB86246)),
              ),
            ],
          )
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({required String label, required IconData icono}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icono, color: const Color(0xFF4A2511)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFB86246), width: 2)),
    );
  }
}