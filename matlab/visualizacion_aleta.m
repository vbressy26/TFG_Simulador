% =========================================================================
% Gemelo Digital - Análisis CFD y Visor 3D (Aleta 2)
% Solucionado: Renderizado 3D estable + Mapas CFD 2D de alta calidad
% =========================================================================
clc; clear; close all;

% --- 1. CREAR LA FIGURA Y LOS EJES ---
f = figure('Name', 'Gemelo Digital - Análisis FSI', 'Color', 'w', ...
           'Position', [50, 50, 1150, 700]);
ax = axes('Parent', f, 'Position', [0.06, 0.2, 0.65, 0.72]);
hold(ax, 'on');
grid(ax, 'on');
colormap(ax, 'jet');

cb = colorbar(ax, 'Visible', 'off'); 

% --- 2. PANELES DE CONTROL (INTERFAZ) ---
% Mantener los resultados y los modos en paneles separados al redimensionar.
panel_res = uipanel('Parent', f, 'Title', 'Resultados ANSYS CFD', ...
          'Units', 'normalized', 'Position', [0.76, 0.48, 0.22, 0.44], ...
          'BackgroundColor', 'w', 'FontWeight', 'bold', 'FontSize', 10);
txt_resultados = uicontrol('Parent', panel_res, 'Style', 'text', 'String', '', ...
          'Units', 'normalized', 'Position', [0.05, 0.06, 0.90, 0.86], ...
          'BackgroundColor', 'w', 'HorizontalAlignment', 'left', 'FontSize', 9);

panel_modos = uipanel('Parent', f, 'Title', 'Visualización', ...
          'Units', 'normalized', 'Position', [0.76, 0.18, 0.22, 0.26], ...
          'BackgroundColor', 'w', 'FontWeight', 'bold', 'FontSize', 10);
uicontrol('Parent', panel_modos, 'Style', 'pushbutton', 'String', '1. Aleta Sola (3D)', ...
          'Units', 'normalized', 'Position', [0.06, 0.66, 0.88, 0.24], ...
          'BackgroundColor', [0.6 0.9 0.6], 'FontWeight', 'bold', ...
          'Callback', @(src, event) dibujarEscena(f, 1));
uicontrol('Parent', panel_modos, 'Style', 'pushbutton', 'String', '2. Campo de Velocidades', ...
          'Units', 'normalized', 'Position', [0.06, 0.36, 0.88, 0.24], ...
          'BackgroundColor', [0.6 0.8 0.95], 'FontWeight', 'bold', ...
          'Callback', @(src, event) dibujarEscena(f, 2));
uicontrol('Parent', panel_modos, 'Style', 'pushbutton', 'String', '3. Presión Estática', ...
          'Units', 'normalized', 'Position', [0.06, 0.06, 0.88, 0.24], ...
          'BackgroundColor', [0.95 0.65 0.65], 'FontWeight', 'bold', ...
          'Callback', @(src, event) dibujarEscena(f, 3));

% Botones de vistas 3D, con posiciones relativas a la ventana.
uicontrol('Parent', f, 'Style', 'pushbutton', 'String', 'Vista Isométrica 3D', ...
          'Units', 'normalized', 'Position', [0.06, 0.04, 0.16, 0.05], ...
          'Callback', @(s,e) cambiarVista3D(ax, 3));
uicontrol('Parent', f, 'Style', 'pushbutton', 'String', 'Vista Lateral', ...
          'Units', 'normalized', 'Position', [0.23, 0.04, 0.14, 0.05], ...
          'Callback', @(s,e) cambiarVista3D(ax, [0, 0]));
uicontrol('Parent', f, 'Style', 'pushbutton', 'String', 'Vista Superior', ...
          'Units', 'normalized', 'Position', [0.38, 0.04, 0.14, 0.05], ...
          'Callback', @(s,e) cambiarVista3D(ax, [0, 90]));

% Guardar objetos en la memoria de la ventana (f)
setappdata(f, 'ax', ax);
setappdata(f, 'cb', cb);
setappdata(f, 'txt_res', txt_resultados);

% Cargar la Aleta 2 y sus datos desde la carpeta de este script.
carpeta_datos = fileparts(mfilename('fullpath'));
cargarAleta(f, carpeta_datos);

% =========================================================================
% FUNCIONES DEL PROGRAMA
% =========================================================================
function cambiarVista3D(ax, angulo)
    view(ax, angulo);
    axis(ax, 'equal', 'tight');
    camlight(ax, 'headlight');
end

function cargarAleta(f, carpeta_datos)
    txt_res = getappdata(f, 'txt_res');
    archivo_stl = fullfile(carpeta_datos, 'aleta2.stl');
    archivo_csv = fullfile(carpeta_datos, 'plao_fsi_3.csv');
    res_str = sprintf('Modelo: Aleta 2 (Modificada)\n----------------------------\nArrastre (Cd): 0.0765\nSustentación (Cl): 0.3084\nFuerza Drag: 38.18 N\nFuerza Lift: 153.95 N');
    txt_res.String = res_str;
    
    % 1. Cargar Geometría STL
    if isfile(archivo_stl)
        modelo = stlread(archivo_stl);
        setappdata(f, 'modelo', modelo);
        disp(['STL cargado correctamente: ', archivo_stl]);
    else
        disp(['ERROR: No se encontró el archivo STL: ', archivo_stl]);
        setappdata(f, 'modelo', []);
    end
    
    % 2. Cargar los datos CFD de la Aleta 2
    if isfile(archivo_csv)
        datos = readmatrix(archivo_csv, 'NumHeaderLines', 1);
        X = datos(:, 2); Y = datos(:, 3); Z = datos(:, 4);
        
        if (max(Z) - min(Z)) > (max(Y) - min(Y))
            Coord2 = Z;
        else
            Coord2 = Y;
        end
        
        P = datos(:, 5); 
        V = datos(:, 6);
        
        xi = linspace(min(X), max(X), 400);
        yi = linspace(min(Coord2), max(Coord2), 400);
        [Xq, Yq] = meshgrid(xi, yi);
        
        F_vel = scatteredInterpolant(X, Coord2, V, 'natural', 'none');
        F_pres = scatteredInterpolant(X, Coord2, P, 'natural', 'none');
        Vq = F_vel(Xq, Yq);
        Pq = F_pres(Xq, Yq);
        
        % Recortar la silueta interior de la Aleta 2
        modelo_act = getappdata(f, 'modelo');
        if ~isempty(modelo_act)
            pts = modelo_act.Points;
            k = boundary(pts(:,1), pts(:,2), 0.8);
            dentro = inpolygon(Xq, Yq, pts(k,1), pts(k,2));
            Vq(dentro) = NaN;
            Pq(dentro) = NaN;
        end
        
        setappdata(f, 'Xq', Xq);
        setappdata(f, 'Yq', Yq);
        setappdata(f, 'Vq', Vq);
        setappdata(f, 'Pq', Pq);
    else
        setappdata(f, 'Xq', []);
    end
    
    % Mostrar la Aleta 2 en 3D al iniciar el visor
    dibujarEscena(f, 1);
end

function dibujarEscena(f, modo)
    ax = getappdata(f, 'ax');
    cb = getappdata(f, 'cb');
    modelo = getappdata(f, 'modelo');
    Xq = getappdata(f, 'Xq');
    Yq = getappdata(f, 'Yq');
    Vq = getappdata(f, 'Vq');
    Pq = getappdata(f, 'Pq');
    
    % IMPORTANTE: Desactivar rotate3d antes de limpiar y NO usar 'reset'
    rotate3d(ax, 'off');
    cla(ax); % Limpia los dibujos sin destruir los ejes ni la barra de color
    delete(findall(ax, 'Type', 'light')); % Apaga las bombillas 3D anteriores
    
    if modo == 1 % --- MODO 1: ALETA SOLA EN 3D ---
        cb.Visible = 'off';
        if ~isempty(modelo)
            patch(ax, 'Faces', modelo.ConnectivityList, ...
                      'Vertices', modelo.Points, ...
                      'FaceColor', [0.2 0.6 0.8], ...
                      'EdgeColor', 'none', ...
                      'FaceLighting', 'gouraud');
            
            view(ax, 3); % Vista 3D
            axis(ax, 'equal', 'tight');
            camlight(ax, 'headlight');
            camlight(ax, 'left');
            material(ax, 'dull');
            grid(ax, 'on');
            xlabel(ax, 'Eje X'); ylabel(ax, 'Eje Y'); zlabel(ax, 'Eje Z');
            title(ax, 'Modelo 3D - Aleta 2');
            rotate3d(ax, 'on'); % Activar rotación con el ratón
        else
            title(ax, 'Error: No se encontró el archivo STL en la carpeta');
        end
        
    elseif modo == 2 || modo == 3 % --- MODOS 2 Y 3: MAPAS CFD 2D ---
        if isempty(Xq)
            % Mantener la vista 3D si faltan los datos CFD de la Aleta 2
            dibujarEscena(f, 1);
            title(ax, 'Aleta 2: No hay datos CFD disponibles');
            return;
        end
        
        view(ax, 2); % Vista 2D plana desde arriba
        
        if modo == 2
            datos_color = Vq;
            titulo_cb = 'Velocidad [m/s]';
            titulo_graf = 'Plano CFD 2D - Campo de Velocidades (Aleta 2)';
        else
            datos_color = Pq;
            titulo_cb = 'Presión Estática [Pa]';
            titulo_graf = 'Plano CFD 2D - Presión Estática (Aleta 2)';
        end
        
        % Dibujar el mapa de calor sin reflejos de luz ('FaceLighting', 'none')
        h_p = pcolor(ax, Xq, Yq, datos_color);
        shading(ax, 'interp');
        h_p.FaceLighting = 'none';
        
        % Dibujar la silueta de la Aleta 2 en gris oscuro encima del fluido
        if ~isempty(modelo)
            patch(ax, 'Faces', modelo.ConnectivityList, ...
                      'Vertices', modelo.Points, ...
                      'FaceColor', [0.25 0.25 0.25], ...
                      'EdgeColor', 'none', ...
                      'FaceLighting', 'none');
        end
        
        cb.Visible = 'on';
        ylabel(cb, titulo_cb);
        
        if modo == 2
            clim(ax, [0, 1.25]); % Rango exacto de ANSYS Fluent
        else
            pmin = prctile(datos_color(:), 5); 
            pmax = prctile(datos_color(:), 95);
            if pmin < pmax, clim(ax, [pmin, pmax]); end
        end
        
        axis(ax, 'equal', 'tight');
        xlabel(ax, 'Eje X (Flujo) [m]'); ylabel(ax, 'Eje Y [m]');
        title(ax, titulo_graf);
    end
    
    drawnow;
end