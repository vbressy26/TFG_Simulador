% =========================================================================
% Gemelo Digital - Análisis CFD y Visor 3D (Aleta 1 y Aleta 2)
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
uicontrol('Style', 'text', 'String', 'Seleccionar Modelo:', ...
          'Position', [880, 620, 220, 20], 'BackgroundColor', 'w', 'FontWeight', 'bold', 'FontSize', 10);
menu_aleta = uicontrol('Style', 'popupmenu', ...
          'String', {'Aleta 1 (NACA Base)', 'Aleta 2 (Modificada CFD)'}, ...
          'Position', [880, 585, 220, 30], 'FontSize', 9, ...
          'Callback', @(src, event) cambiarAleta(f, src.Value));

panel_res = uipanel('Title', 'Resultados ANSYS CFD', ...
          'Position', [0.76, 0.35, 0.21, 0.25], 'BackgroundColor', 'w', 'FontWeight', 'bold', 'FontSize', 10);
txt_resultados = uicontrol('Parent', panel_res, 'Style', 'text', 'String', '', ...
          'Position', [10, 10, 210, 120], 'BackgroundColor', 'w', 'HorizontalAlignment', 'left', 'FontSize', 9);

% Botones de Modo (Geometría 3D, Velocidad 2D, Presión 2D)
uicontrol('Style', 'pushbutton', 'String', '1. Aleta Sola (3D)', ...
          'Position', [880, 260, 220, 35], 'BackgroundColor', [0.6 0.9 0.6], 'FontWeight', 'bold', ...
          'Callback', @(src, event) dibujarEscena(f, 1));
uicontrol('Style', 'pushbutton', 'String', '2. Campo de Velocidades', ...
          'Position', [880, 210, 220, 35], 'BackgroundColor', [0.6 0.8 0.95], 'FontWeight', 'bold', ...
          'Callback', @(src, event) dibujarEscena(f, 2));
uicontrol('Style', 'pushbutton', 'String', '3. Presión Estática', ...
          'Position', [880, 160, 220, 35], 'BackgroundColor', [0.95 0.65 0.65], 'FontWeight', 'bold', ...
          'Callback', @(src, event) dibujarEscena(f, 3));

% Botones de Vistas 3D abajo
uicontrol('Style', 'pushbutton', 'String', 'Vista Isométrica 3D', 'Position', [60, 25, 130, 30], ...
          'Callback', @(s,e) cambiarVista3D(ax, 3));
uicontrol('Style', 'pushbutton', 'String', 'Vista Lateral', 'Position', [200, 25, 130, 30], ...
          'Callback', @(s,e) cambiarVista3D(ax, [0, 0]));
uicontrol('Style', 'pushbutton', 'String', 'Vista Superior', 'Position', [340, 25, 130, 30], ...
          'Callback', @(s,e) cambiarVista3D(ax, [0, 90]));

% Guardar objetos en la memoria de la ventana (f)
setappdata(f, 'ax', ax);
setappdata(f, 'cb', cb);
setappdata(f, 'txt_res', txt_resultados);

% Arrancar directamente mostrando la Aleta 1 en 3D
cambiarAleta(f, 1);

% =========================================================================
% FUNCIONES DEL PROGRAMA
% =========================================================================
function cambiarVista3D(ax, angulo)
    view(ax, angulo);
    axis(ax, 'equal', 'tight');
    camlight(ax, 'headlight');
end

function cambiarAleta(f, opcion)
    txt_res = getappdata(f, 'txt_res');
    setappdata(f, 'opcion', opcion);
    
    if opcion == 1
        % Buscar el STL de la Aleta 1 con cualquiera de los nombres que tienes
        if isfile('aleta.STL')
            archivo_stl = 'aleta.STL';
        elseif isfile('aleta.stl')
            archivo_stl = 'aleta.stl';
        else
            archivo_stl = 'NACA 0012 Airfoil Wing.stl';
        end
        archivo_csv = ''; % En la Aleta 1 omitimos el CSV defectuoso
        res_str = sprintf('Modelo: Aleta 1 (Base)\n----------------------------\nModo: Visualización 3D CAD\n(Selecciona Aleta 2 para\nver el análisis CFD)');
    else
        if isfile('aleta2.STL')
            archivo_stl = 'aleta2.STL';
        else
            archivo_stl = 'aleta2.stl';
        end
        archivo_csv = 'plao_fsi_3.csv'; 
        res_str = sprintf('Modelo: Aleta 2 (Modificada)\n----------------------------\nArrastre (Cd): 0.0765\nSustentación (Cl): 0.3084\nFuerza Drag: 38.18 N\nFuerza Lift: 153.95 N');
    end
    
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
    
    % 2. Cargar CSV (Solo para la Aleta 2)
    if ~isempty(archivo_csv) && isfile(archivo_csv)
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
    
    % Mostrar siempre la Aleta en 3D al cambiar en el desplegable
    dibujarEscena(f, 1);
end

function dibujarEscena(f, modo)
    ax = getappdata(f, 'ax');
    cb = getappdata(f, 'cb');
    opcion = getappdata(f, 'opcion');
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
            title(ax, sprintf('Modelo 3D - Aleta %d', opcion));
            rotate3d(ax, 'on'); % Activar rotación con el ratón
        else
            title(ax, 'Error: No se encontró el archivo STL en la carpeta');
        end
        
    elseif modo == 2 || modo == 3 % --- MODOS 2 Y 3: MAPAS CFD 2D ---
        if isempty(Xq)
            % Si estamos en la Aleta 1 (sin datos CFD), mantenemos su vista 3D y avisamos
            dibujarEscena(f, 1);
            title(ax, 'Aleta 1: Solo modelo 3D disponible (Cambia a Aleta 2 para ver el CFD)');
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