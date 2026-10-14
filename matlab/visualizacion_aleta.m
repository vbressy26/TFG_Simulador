% =========================================================================
% Prueba de Concepto (PoC)
% Visualización del modelo 3D de la aleta con Interfaz y Plano FSI
% =========================================================================
clc; clear; close all;

% 1. Cargar el archivo STL
disp('Cargando geometría de la aleta...');
modelo = stlread('NACA 0012 Airfoil Wing.stl');

% 2. Cargar los datos del plano exportados de ANSYS
disp('Cargando datos del plano FSI...');
try
    % ¡ACTUALIZADO AL NUEVO ARCHIVO!
    datos_plano = readmatrix('plano_fsi_2.csv', 'NumHeaderLines', 1); 
    
    % Asignamos las columnas (ajusta si la presión está en otra columna)
    x_plano = datos_plano(:, 2);
    y_plano = datos_plano(:, 3);
    z_plano = datos_plano(:, 4);
    
    % Si ya has exportado la presión o velocidad, pon la columna 5 o 6.
    % Si no, seguimos usando Z temporalmente.
    if size(datos_plano, 2) >= 5
        valores_plano = datos_plano(:, 5); 
    else
        valores_plano = z_plano; 
    end
    
    disp('Archivo cargado correctamente.');
catch
    disp('Error al cargar el archivo CSV. Revisa el nombre o la ruta.');
end

% 3. Crear la figura 3D con tamaño ampliado
f = figure('Name', 'Visualización de la Aleta y Plano FSI', 'Color', 'w', ...
           'Position', [100, 100, 800, 600]);
% Fijamos el tamaño de los ejes firmemente para que la Colorbar no lo deforme
ax = axes('Parent', f, 'Position', [0.1, 0.2, 0.75, 0.7]);
hold on;

% Dibujar la pieza (Aleta) y guardarla en la variable 'h_aleta'
h_aleta = patch('Faces', modelo.ConnectivityList, ...
      'Vertices', modelo.Points, ...
      'FaceColor', [0.2 0.6 0.8], ... 
      'EdgeColor', 'none', ...
      'FaceLighting', 'gouraud', 'Parent', ax);

% Dibujar el plano de ANSYS y guardarlo en la variable 'h_plano' (OCULTO por defecto)
% Hemos bajado el tamaño del punto (de 20 a 10) para que no pete si hay muchos datos
h_plano = scatter3(x_plano, y_plano, z_plano, 10, valores_plano, 'filled', ...
                   'Parent', ax, 'Visible', 'off');

colormap(ax, 'jet'); % Mapa de colores de ANSYS
cb = colorbar(ax, 'Visible', 'off'); % Barra de colores (oculta por defecto)
ylabel(cb, 'Presión / Velocidad');
hold off;

% 4. Configurar luces y ejes
camlight('headlight');
camlight('left'); 
material('dull');
axis equal tight; 
grid on;
xlabel('Eje X'); ylabel('Eje Y'); zlabel('Eje Z');
title(ax, 'Visualización del Gemelo Digital');
view(ax, 3); % Vista 3D inicial
rotate3d(ax, 'on');

% =========================================================================
% 5. Mini Interfaz (Botones de vistas)
% =========================================================================
uicontrol('Style', 'pushbutton', 'String', 'Vista Isométrica', ...
          'Position', [50, 20, 100, 30], ...
          'Callback', @(src, event) {view(ax, 3), cameratoolbar(f, 'ResetCamera')});

uicontrol('Style', 'pushbutton', 'String', 'Vista Lateral', ...
          'Position', [160, 20, 100, 30], ...
          'Callback', @(src, event) {view(ax, [0, 0]), cameratoolbar(f, 'ResetCamera')});

uicontrol('Style', 'pushbutton', 'String', 'Vista Superior', ...
          'Position', [270, 20, 100, 30], ...
          'Callback', @(src, event) {view(ax, [0, 90]), cameratoolbar(f, 'ResetCamera')});

% =========================================================================
% 6. NUEVOS BOTONES: INTERRUPTORES DE ALETA / PLANO
% =========================================================================
uicontrol('Style', 'pushbutton', 'String', 'Abrir Plano FSI', ...
          'Position', [450, 20, 120, 30], ...
          'BackgroundColor', [0.9 0.6 0.6], ... 
          'Callback', @(src, event) mostrarPlano(h_aleta, h_plano, cb, ax));

uicontrol('Style', 'pushbutton', 'String', 'Volver a Aleta', ...
          'Position', [580, 20, 120, 30], ...
          'BackgroundColor', [0.6 0.9 0.6], ... 
          'Callback', @(src, event) mostrarAleta(h_aleta, h_plano, cb, ax));

disp('Interfaz cargada. Puedes usar los botones para cambiar entre Aleta y Plano FSI.');

% =========================================================================
% FUNCIONES DE LOS BOTONES (Callbacks)
% =========================================================================
function mostrarPlano(h_aleta, h_plano, cb, ax)
    h_aleta.Visible = 'off';   
    h_plano.Visible = 'on';    
    cb.Visible = 'on';         
    title(ax, 'Plano de ANSYS (Presión/Velocidad)');
    drawnow; % Fuerza a MATLAB a actualizar los gráficos sin "tirones"
end

function mostrarAleta(h_aleta, h_plano, cb, ax)
    h_plano.Visible = 'off';   
    cb.Visible = 'off';        
    h_aleta.Visible = 'on';    
    title(ax, 'Visualización de la Aleta 3D');
    drawnow; % Fuerza a MATLAB a actualizar los gráficos sin "tirones"
end