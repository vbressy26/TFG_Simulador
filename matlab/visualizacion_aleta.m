% =========================================================================
% Prueba de Concepto (PoC)
% Visualización del modelo 3D de la aleta con Interfaz y Zoom automático
% =========================================================================

clc; clear; close all;

% 1. Cargar el archivo STL
disp('Cargando geometría de la aleta...');
modelo = stlread('aleta.stl');

% 2. Crear la figura 3D con tamaño ampliado
f = figure('Name', 'Visualización de la Aleta - Interfaz', 'Color', 'w', ...
           'Position', [100, 100, 800, 600]);

% Crear los ejes dejando espacio abajo para los botones
ax = axes('Parent', f, 'Position', [0.1, 0.2, 0.8, 0.7]);

% Dibujar la pieza
patch('Faces', modelo.ConnectivityList, ...
      'Vertices', modelo.Points, ...
      'FaceColor', [0.2 0.6 0.8], ... 
      'EdgeColor', 'none', ...
      'FaceLighting', 'gouraud', 'Parent', ax);

% 3. Configurar luces y ejes (El comando "tight" es la clave del zoom)
camlight('headlight');
camlight('left'); 
material('dull');
axis equal tight; % <--- "tight" fuerza a recortar todo el espacio vacío
grid on;
xlabel('Eje X'); ylabel('Eje Y'); zlabel('Eje Z');
view(ax, 3); % Vista 3D inicial

% Activar la herramienta de rotar por defecto
rotate3d(ax, 'on');

% =========================================================================
% 4. Mini Interfaz (Botones de vistas con auto-ajuste de cámara)
% =========================================================================
uicontrol('Style', 'pushbutton', 'String', 'Vista Isométrica', ...
          'Position', [150, 20, 120, 30], ...
          'Callback', @(src, event) {view(ax, 3), cameratoolbar(f, 'ResetCamera')});

uicontrol('Style', 'pushbutton', 'String', 'Vista Lateral', ...
          'Position', [320, 20, 120, 30], ...
          'Callback', @(src, event) {view(ax, [0, 0]), cameratoolbar(f, 'ResetCamera')});

uicontrol('Style', 'pushbutton', 'String', 'Vista Superior', ...
          'Position', [490, 20, 120, 30], ...
          'Callback', @(src, event) {view(ax, [0, 90]), cameratoolbar(f, 'ResetCamera')});

disp('Interfaz cargada. Puedes usar los botones inferiores.');