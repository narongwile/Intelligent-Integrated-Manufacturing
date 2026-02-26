function ManufacturingExercisesApp
% ManufacturingExercisesApp - Unified GUI for Manufacturing Exercises 1-3
% Exercise 1: Machine Tool Movement Forms (W/T/-)
% Exercise 2: Cusp Height Estimation (H = f^2 / 8rn^2t^2)
% Exercise 3: Machining Order & 3D Part Visualization
% Author: Narongkorn Buanarth | A2TE KMUTT

    %% Create Main Figure
    fig = uifigure('Name','Intelligent & Integrated Manufacturing — Exercises 1-3',...
        'Position',[80 80 1280 780],'Color',[0.96 0.97 0.98]);

    % Header
    uilabel(fig,'Position',[20 740 900 30],...
        'Text','Intelligent & Integrated Manufacturing — Narongkorn Buanarth | A2TE KMUTT',...
        'FontSize',16,'FontWeight','bold','FontColor',[0 0.33 0.65]);

    % Tab Group
    tg = uitabgroup(fig,'Position',[10 10 1260 725]);
    tab1 = uitab(tg,'Title',' Exercise #1: Movement Forms ');
    tab2 = uitab(tg,'Title',' Exercise #2: Cusp Height ');
    tab3 = uitab(tg,'Title',' Exercise #3: Machining Order ');

    %% ===== TAB 1: Machine Tool Movement Forms =====
    buildTab1(tab1);

    %% ===== TAB 2: Cusp Height =====
    buildTab2(tab2);

    %% ===== TAB 3: Machining Order =====
    buildTab3(tab3);
end

%% ========================================================================
%  TAB 1 — Machine Tool Movement Forms (with 3D Animation)
%% ========================================================================
function buildTab1(tab)
    data = {
        'Lathe',              'W','-','T','-','T';
        'Drilling machine',   'T','-','-','-','T';
        'Boring machine',     'T','-','W,T','T','T';
        'Milling machine',    'T','-','W,T','W,T','W,T';
        'Planer',             '-','W','-','T','T';
        'Shaper',             '-','T','-','W','T,W';
        'Vertical shaper',    '-','T','W','W','-';
        'Broaching machine',  '-','T','-','(T)','-';
        'Surface grinder',    'T','-','W','-','W';
        'Cylindrical grinder','T','-','W','T,W','-';
        'Machining center',   'T','-','W,T','W,T','W,T';
        'Honing machine',     'T','T','-','-','W'};

    uilabel(tab,'Position',[20 645 500 30],...
        'Text','Exercise #1: Movement Form of Machine Tool',...
        'FontSize',15,'FontWeight','bold','FontColor',[0 0.33 0.65]);
    uilabel(tab,'Position',[20 625 500 20],...
        'Text','W = Workpiece, T = Tool, - = None',...
        'FontSize',11,'FontColor',[0.4 0.4 0.4]);

    uitable(tab,'Position',[20 250 580 370],...
        'Data',data,...
        'ColumnName',{'Machine Tool','Rotary','Linear','x','y','z'},...
        'ColumnWidth',{150,70,70,60,60,60},...
        'FontSize',12,'RowStriping','on');

    uilabel(tab,'Position',[620 645 200 25],...
        'Text','Select machine to visualize:',...
        'FontSize',12,'FontWeight','bold');
    dd = uidropdown(tab,'Position',[620 615 220 28],...
        'Items',data(:,1),'Value',data{1,1},'FontSize',12);

    btnAnim = uibutton(tab,'Position',[860 615 130 28],...
        'Text','▶ Animate 3D','FontSize',11,'FontWeight','bold',...
        'BackgroundColor',[0.18 0.55 0.34],'FontColor','w');

    % 2D Schematic axes
    ax2d = uiaxes(tab,'Position',[620 340 600 270]);
    % 3D Motion axes
    ax3d = uiaxes(tab,'Position',[620 10 600 320]);

    dd.ValueChangedFcn = @(~,~) drawMachine3D(dd.Value, data, ax2d, ax3d, 0);
    btnAnim.ButtonPushedFcn = @(~,~) animateMachine(dd.Value, data, ax3d, btnAnim);
    drawMachine3D(data{1,1}, data, ax2d, ax3d, 0);
end

function animateMachine(name, data, ax3d, btn)
    btn.Enable = 'off'; btn.Text = '⏳ Running...';
    idx = find(strcmp(data(:,1), name)); row = data(idx,:);
    nFrames = 60;
    for fr = 1:nFrames
        t = fr / nFrames;
        cla(ax3d); hold(ax3d,'on');
        view(ax3d, 135 + 60*t, 20 + 10*sin(2*pi*t));
        grid(ax3d,'on');
        set(ax3d,'XLim',[-4 9],'YLim',[-4 6],'ZLim',[-2 6]);
        xlabel(ax3d,'X'); ylabel(ax3d,'Y'); zlabel(ax3d,'Z');
        title(ax3d,[name ' — 3D Animation'],'FontSize',13);
        light(ax3d,'Position',[10 -5 10]);

        angle = t * 4 * pi; % rotation angle
        osc = sin(t * 4 * pi); % oscillation for linear motion

        % Draw workpiece
        if strcmp(row{2},'W') % Workpiece rotates (e.g. Lathe)
            [cx,cy,cz] = cylinder([1.2 1.2],30);
            cz = cz * 4 - 0.5;
            % Rotate cylinder around Z axis
            xr = cx*cos(angle) - cy*sin(angle);
            yr = cx*sin(angle) + cy*cos(angle);
            surf(ax3d, xr+2, cz+1, yr+1.2,'FaceColor',[0.55 0.78 1],...
                'EdgeColor','none','FaceAlpha',0.7);
        elseif strcmp(row{3},'W') % Workpiece linear (Planer)
            drawBox3D(ax3d,[osc*1.5 0 0],[4 2 1.5],[0.55 0.78 1],0.6);
        else
            drawBox3D(ax3d,[0 0 0],[4 2 1.5],[0.55 0.78 1],0.6);
        end

        % Draw tool
        if strcmp(row{2},'T') % Tool rotates (Drill, Mill, Grinder)
            [cx,cy,cz] = cylinder([0.4 0.6],20);
            cz = cz * 1.5 + 2;
            xr = cx*cos(angle) - cy*sin(angle) + 2;
            yr = cx*sin(angle) + cy*cos(angle) + 1;
            surf(ax3d, xr, yr*0.5+0.8, cz,'FaceColor',[0.9 0.4 0.4],...
                'EdgeColor','none','FaceAlpha',0.8);
            % Spindle
            drawBox3D(ax3d,[1.7 0.6 3.5],[0.6 0.4 1.5],[0.6 0.6 0.6],0.7);
        elseif strcmp(row{3},'T') % Tool linear (Shaper)
            tx = 1.5 + osc * 1.5;
            drawBox3D(ax3d,[tx 0.3 2],[1.2 1.4 1],[0.9 0.4 0.4],0.7);
            % Ram
            drawBox3D(ax3d,[tx-0.5 0.5 3],[2.2 1 0.4],[0.6 0.6 0.6],0.7);
        else
            drawBox3D(ax3d,[1.5 0.3 2],[1.2 1.4 1],[0.9 0.4 0.4],0.7);
        end

        % Animated feed arrows
        feedLabels = {'x','y','z'};
        feedColors = {[0.2 0.7 0.2],[0.2 0.4 0.9],[0.7 0.2 0.7]};
        feedOffs = [1 0 0; 0 1 0; 0 0 1];
        for k=1:3
            val = row{3+k};
            if ~strcmp(val,'-')
                sp = [5.5, 1, 0.75];
                pulse = 0.5 + 0.5*sin(angle + k);
                d = feedOffs(k,:) * (1.2 * pulse);
                quiver3(ax3d,sp(1),sp(2),sp(3),d(1),d(2),d(3),...
                    'Color',feedColors{k},'LineWidth',2.5,'MaxHeadSize',0.4);
                text(ax3d,sp(1)+feedOffs(k,1)*1.8,sp(2)+feedOffs(k,2)*1.8,...
                    sp(3)+feedOffs(k,3)*1.8,['Feed ' feedLabels{k}],...
                    'Color',feedColors{k},'FontWeight','bold','FontSize',9);
            end
        end

        % Cutting motion trail
        if strcmp(row{2},'W') || strcmp(row{2},'T')
            th2 = linspace(0, angle, 80);
            if strcmp(row{2},'W')
                plot3(ax3d,2+1.5*cos(th2),1+1.5*sin(th2),1.2*ones(size(th2)),...
                    'Color',[1 0.5 0 ],'LineWidth',2);
            else
                plot3(ax3d,2+0.7*cos(th2),1+0.7*sin(th2),2.8*ones(size(th2)),...
                    'Color',[1 0.5 0],'LineWidth',2);
            end
        end

        hold(ax3d,'off');
        drawnow; pause(0.03);
    end
    btn.Enable = 'on'; btn.Text = '▶ Animate 3D';
end

function drawMachine3D(name, data, ax2d, ax3d, ~)
    idx = find(strcmp(data(:,1), name)); row = data(idx,:);

    % ---- 2D Schematic ----
    cla(ax2d); hold(ax2d,'on'); axis(ax2d,'equal');
    set(ax2d,'XLim',[-2 8],'YLim',[-2 6],'XTick',[],'YTick',[]);
    title(ax2d, [name ' — Schematic'], 'FontSize',13);
    fill(ax2d,[0 5 5 0],[0 0 2.5 2.5],[0.7 0.85 1],'EdgeColor','k','LineWidth',1.5);
    text(ax2d,2.5,1.25,'Workpiece','HorizontalAlignment','center','FontSize',10,'FontWeight','bold');
    fill(ax2d,[2 3.5 3.5 2],[3 3 4.5 4.5],[0.9 0.5 0.5],'EdgeColor','k','LineWidth',1.5);
    text(ax2d,2.75,3.75,'Tool','HorizontalAlignment','center','FontSize',10,'FontWeight','bold','Color','w');
    if strcmp(row{2},'W')
        th=linspace(0,1.5*pi,50);
        plot(ax2d,2.5+1.8*cos(th),1.25+1.8*sin(th),'Color',[1 0.5 0],'LineWidth',2.5);
        text(ax2d,-1.5,2,'Rotary (W)','Color',[1 0.5 0],'FontWeight','bold','FontSize',9);
    elseif strcmp(row{2},'T')
        th=linspace(0,1.5*pi,50);
        plot(ax2d,2.75+0.8*cos(th),3.75+0.8*sin(th),'Color',[1 0.5 0],'LineWidth',2.5);
        text(ax2d,0.5,5,'Rotary (T)','Color',[1 0.5 0],'FontWeight','bold','FontSize',9);
    end
    if strcmp(row{3},'W')
        quiver(ax2d,0,1.25,1.5,0,'Color',[1 0.5 0],'LineWidth',2,'MaxHeadSize',0.5);
        text(ax2d,0.2,0.6,'Linear (W)','Color',[1 0.5 0],'FontWeight','bold','FontSize',9);
    elseif strcmp(row{3},'T')
        quiver(ax2d,2.75,4.5,1.5,0,'Color',[1 0.5 0],'LineWidth',2,'MaxHeadSize',0.5);
        text(ax2d,3,5.2,'Linear (T)','Color',[1 0.5 0],'FontWeight','bold','FontSize',9);
    end
    feedLabels={'x','y','z'}; feedColors={[0.2 0.6 0.2],[0.2 0.4 0.8],[0.6 0.2 0.6]};
    ypos=[0.3,-0.3,-0.9];
    for k=1:3
        val=row{3+k};
        if ~strcmp(val,'-')
            quiver(ax2d,5.5,2+ypos(k),1.2,0,'Color',feedColors{k},'LineWidth',2,'MaxHeadSize',0.5);
            text(ax2d,7,2+ypos(k),['Feed ' feedLabels{k} ' (' val ')'],...
                'Color',feedColors{k},'FontWeight','bold','FontSize',9);
        end
    end
    hold(ax2d,'off');

    % ---- Static 3D ----
    cla(ax3d); hold(ax3d,'on');
    view(ax3d,135,25); grid(ax3d,'on');
    set(ax3d,'XLim',[-4 9],'YLim',[-4 6],'ZLim',[-2 6]);
    xlabel(ax3d,'X'); ylabel(ax3d,'Y'); zlabel(ax3d,'Z');
    title(ax3d,[name ' — 3D Motion (click Animate)'],'FontSize',13);
    light(ax3d,'Position',[10 -5 10]);
    drawBox3D(ax3d,[0 0 0],[4 2 1.5],[0.55 0.78 1],0.5);
    drawBox3D(ax3d,[1.5 0.3 2],[1.2 1.4 1],[0.9 0.4 0.4],0.6);
    if strcmp(row{2},'W')||strcmp(row{2},'T')
        th=linspace(0,1.4*pi,40);
        if strcmp(row{2},'W')
            plot3(ax3d,2+1.5*cos(th),1+1.5*sin(th),0.75*ones(size(th)),'Color',[1 0.5 0],'LineWidth',2.5);
        else
            plot3(ax3d,2+0.7*cos(th),1+0.7*sin(th),2.6*ones(size(th)),'Color',[1 0.5 0],'LineWidth',2.5);
        end
    end
    feedStart=[5 1 0.75]; feedOffs=[1 0 0;0 1 0;0 0 1];
    for k=1:3; val=row{3+k};
        if ~strcmp(val,'-')
            d=feedOffs(k,:)*1.5;
            quiver3(ax3d,feedStart(1),feedStart(2),feedStart(3),d(1),d(2),d(3),...
                'Color',feedColors{k},'LineWidth',2,'MaxHeadSize',0.3);
        end
    end
    hold(ax3d,'off');
end

%% ========================================================================
%  TAB 2 — Cusp Height Estimation (with 3D Animation)
%% ========================================================================
function buildTab2(tab)
    uilabel(tab,'Position',[20 645 500 30],...
        'Text','Exercise #2: Cusp Height Estimation (Face Milling)',...
        'FontSize',15,'FontWeight','bold','FontColor',[0 0.33 0.65]);
    uilabel(tab,'Position',[20 610 450 30],...
        'Text','H = f² / (8·r·n²·t²)  [mm]',...
        'FontSize',14,'FontColor',[0.8 0.2 0.1],'FontWeight','bold');

    pnl = uipanel(tab,'Position',[20 420 300 190],'Title','Parameters',...
        'FontSize',12,'FontWeight','bold');
    labels = {'Feed rate f [mm/min]:','Spindle speed n [1/min]:',...
              'Nose radius r [mm]:','Number of tips t:'};
    defaults = [200, 1000, 0.8, 4];
    yp = [140 105 70 35];
    edits = gobjects(1,4);
    for k = 1:4
        uilabel(pnl,'Position',[10 yp(k) 170 22],'Text',labels{k},'FontSize',11);
        edits(k) = uieditfield(pnl,'numeric','Position',[200 yp(k) 80 24],...
            'Value',defaults(k),'FontSize',11);
    end

    lblFz = uilabel(tab,'Position',[20 385 300 28],...
        'Text','fz = ...','FontSize',13,'FontWeight','bold','FontColor',[0.1 0.4 0.7]);
    lblH = uilabel(tab,'Position',[20 358 300 28],...
        'Text','H = ...','FontSize',14,'FontWeight','bold','FontColor',[0.8 0.15 0.1]);

    btn = uibutton(tab,'Position',[20 320 150 32],'Text','Calculate',...
        'FontSize',12,'FontWeight','bold','BackgroundColor',[0 0.47 0.84],'FontColor','w');

    btnAnim = uibutton(tab,'Position',[180 320 160 32],...
        'Text','▶ Animate Milling','FontSize',11,'FontWeight','bold',...
        'BackgroundColor',[0.18 0.55 0.34],'FontColor','w');

    ax2d = uiaxes(tab,'Position',[340 350 880 320]);
    ax3d = uiaxes(tab,'Position',[20 10 600 300]);
    axBar = uiaxes(tab,'Position',[640 10 580 300]);

    btn.ButtonPushedFcn = @(~,~) calculateCusp(edits, lblFz, lblH, ax2d, ax3d, axBar);
    btnAnim.ButtonPushedFcn = @(~,~) animateMilling(edits, ax3d, btnAnim);
    calculateCusp(edits, lblFz, lblH, ax2d, ax3d, axBar);
end

function animateMilling(edits, ax3d, btn)
    btn.Enable = 'off'; btn.Text = '⏳ Milling...';
    f = edits(1).Value; n = edits(2).Value;
    r = edits(3).Value; t = edits(4).Value;
    fz = f/(n*t); H = f^2/(8*r*n^2*t^2);

    xLen = 10; yLen = 6;
    [Xg, Yg] = meshgrid(linspace(0,xLen,200), linspace(0,yLen,150));

    nFrames = 50;
    cutterR = 1.5; % visual cutter radius
    for fr = 1:nFrames
        prog = fr/nFrames;
        cutterX = -2 + (xLen+4) * prog; % cutter center X position

        cla(ax3d); hold(ax3d,'on');
        az = 135 + 30*prog; el = 45 + 15*sin(2*pi*prog);
        view(ax3d, az, el); grid(ax3d,'on');
        light(ax3d,'Position',[15 -10 10]);

        % Build surface only behind the cutter
        Z = zeros(size(Xg));
        maxCuspX = cutterX - cutterR;
        for i = 0:ceil(xLen/fz)
            cx = i * fz;
            if cx > maxCuspX; continue; end
            dist2 = (Xg - cx).^2;
            arcZ = sqrt(max(r^2 - dist2, 0)) - r + H;
            Z = max(Z, arcZ);
        end
        Z = max(Z, 0);
        % Uncut region stays flat at H
        Z(Xg > maxCuspX) = H;

        % Workpiece base
        surf(ax3d, Xg, Yg, Z - H*1.5, 'FaceColor',[0.5 0.75 1],...
            'EdgeColor','none','FaceAlpha',0.85);

        % Cusp surface on top
        Zmask = Z; Zmask(Xg > maxCuspX) = NaN;
        surf(ax3d, Xg, Yg, Zmask, 'EdgeColor','none','FaceAlpha',0.9);
        colormap(ax3d, parula);

        % Face milling cutter (rotating disc)
        angle = prog * 20 * pi;
        th = linspace(0, 2*pi, 40);
        % Cutter body
        [ccx, ccy, ccz] = cylinder(cutterR, 30);
        ccz = ccz * 0.5 + H;
        surf(ax3d, ccx + cutterX, ccy + yLen/2, ccz,...
            'FaceColor',[0.85 0.3 0.3],'EdgeColor','none','FaceAlpha',0.7);

        % Rotating insert markers
        for ins = 1:t
            iAngle = angle + (ins-1)*2*pi/t;
            ix = cutterX + cutterR*0.8*cos(iAngle);
            iy = yLen/2 + cutterR*0.8*sin(iAngle);
            plot3(ax3d, ix, iy, H+0.25, 'ks', 'MarkerSize',8,'MarkerFaceColor','k');
        end

        % Spindle above
        drawBox3D(ax3d,[cutterX-0.3 yLen/2-0.3 H+0.5],[0.6 0.6 2],[0.5 0.5 0.5],0.7);

        % Cusp height annotation
        if maxCuspX > 2*fz
            midX = floor(maxCuspX/fz/2)*fz + fz/2;
            plot3(ax3d,[midX midX],[yLen+0.5 yLen+0.5],[0 H],'r-','LineWidth',2);
            text(ax3d,midX,yLen+0.8,H/2,sprintf('H=%.4f',H),...
                'Color','r','FontWeight','bold','FontSize',9);
        end

        xlabel(ax3d,'Feed X [mm]'); ylabel(ax3d,'Cross Y [mm]'); zlabel(ax3d,'Z [mm]');
        title(ax3d,sprintf('3D Face Milling Animation (%.0f%%)',prog*100),'FontSize',13);
        set(ax3d,'XLim',[-3 xLen+3],'YLim',[-1 yLen+2],'ZLim',[-H*3 H*5+1]);
        hold(ax3d,'off');
        drawnow; pause(0.04);
    end
    btn.Enable = 'on'; btn.Text = '▶ Animate Milling';
end

function calculateCusp(edits, lblFz, lblH, ax2d, ax3d, axBar)
    f = edits(1).Value; n = edits(2).Value;
    r = edits(3).Value; t = edits(4).Value;

    fz = f / (n * t);
    H  = f^2 / (8 * r * n^2 * t^2);

    lblFz.Text = sprintf('f_z = f/(n·t) = %.4f mm/tooth', fz);
    lblH.Text  = sprintf('H = f²/(8rn²t²) = %.6f mm = %.3f µm', H, H*1000);

    % ---- 2D Cusp Profile ----
    cla(ax2d); hold(ax2d,'on'); grid(ax2d,'on');
    nCusps = 8;
    xAll = []; yAll = [];
    for i = 0:nCusps-1
        cx = i * fz;
        theta = linspace(0, pi, 200);
        xArc = cx + r * cos(theta);
        yArc = r * sin(theta) - r + H;
        yArc = max(yArc, 0);
        xAll = [xAll, xArc]; yAll = [yAll, yArc];
    end
    fill(ax2d, [xAll fliplr(xAll)], [yAll -0.02*ones(size(yAll))], ...
        [0.7 0.85 1], 'EdgeColor','none','FaceAlpha',0.5);
    plot(ax2d, xAll, yAll, 'Color',[0 0.33 0.65], 'LineWidth', 2);
    plot(ax2d, [0 (nCusps-1)*fz], [0 0], 'k-', 'LineWidth',1.5);

    % H annotation
    midX = (nCusps/2 - 0.5) * fz;
    plot(ax2d, [midX midX], [0 H], 'r-', 'LineWidth', 2);
    plot(ax2d, midX, H, 'rv', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    text(ax2d, midX+fz*0.15, H/2, sprintf('H = %.4f mm', H),...
        'Color','r','FontSize',11,'FontWeight','bold');

    % fz annotation
    plot(ax2d, [0 fz], [-0.003 -0.003], 'm-', 'LineWidth', 2);
    text(ax2d, fz/2, -0.006, sprintf('f_z = %.4f', fz),...
        'Color',[0.6 0 0.6],'FontSize',10,'HorizontalAlignment','center');

    xlabel(ax2d, 'Feed direction [mm]'); ylabel(ax2d, 'Height [mm]');
    title(ax2d, sprintf('2D Cusp Profile (H = %.4f mm, f_z = %.4f mm)', H, fz),'FontSize',13);
    ylim(ax2d, [-0.01 max(H*3, 0.005)]);
    hold(ax2d,'off');

    % ---- 3D Face-Milled Surface ----
    cla(ax3d);
    xLen = 10; yLen = 8;
    [X, Y] = meshgrid(linspace(0, xLen, 300), linspace(0, yLen, 250));
    Z = zeros(size(X));
    for i = 0:ceil(xLen/fz)
        cx = i * fz;
        dist2 = (X - cx).^2;
        arcZ = sqrt(max(r^2 - dist2, 0)) - r + H;
        Z = max(Z, arcZ);
    end
    Z = max(Z, 0);
    surf(ax3d, X, Y, Z, 'EdgeColor','none','FaceAlpha',0.9);
    colormap(ax3d, parula);
    colorbar(ax3d);
    view(ax3d, 135, 55);
    xlabel(ax3d,'Feed X [mm]'); ylabel(ax3d,'Cross Y [mm]'); zlabel(ax3d,'Height [mm]');
    title(ax3d, sprintf('3D Face-Milled Surface (H = %.4f mm)', H),'FontSize',13);
    axis(ax3d,'tight'); grid(ax3d,'on');

    % ---- Sensitivity Bar Chart ----
    cla(axBar); hold(axBar,'on');
    factors = {'f ×2','n ×2','t ×2','r ×2'};
    Hbase = H;
    H_vals = [
        (2*f)^2/(8*r*n^2*t^2),       % f doubled
        f^2/(8*r*(2*n)^2*t^2),        % n doubled
        f^2/(8*r*n^2*(2*t)^2),        % t doubled
        f^2/(8*(2*r)*n^2*t^2)         % r doubled
    ];
    ratios = H_vals / Hbase;
    colors = [0.9 0.3 0.3; 0.3 0.7 0.3; 0.3 0.3 0.8; 0.7 0.5 0.2];
    b = bar(axBar, 1:4, ratios, 0.6);
    b.FaceColor = 'flat';
    b.CData = colors;
    yline(axBar, 1, 'k--', 'LineWidth', 1.5);
    set(axBar, 'XTick', 1:4, 'XTickLabel', factors);
    ylabel(axBar, 'H ratio vs baseline');
    title(axBar, 'Effect of Doubling Each Parameter on H','FontSize',13);
    for k=1:4
        text(axBar, k, ratios(k)+0.05, sprintf('%.2fx',ratios(k)),...
            'HorizontalAlignment','center','FontWeight','bold','FontSize',10);
    end
    hold(axBar,'off');
end

%% ========================================================================
%  TAB 3 — Machining Order & 3D Part (with Animation)
%% ========================================================================
function buildTab3(tab)
    uilabel(tab,'Position',[20 645 600 30],...
        'Text','Exercise #3: Machining Method & Order (130×30×90 mm, S45C)',...
        'FontSize',15,'FontWeight','bold','FontColor',[0 0.33 0.65]);

    % Process data
    procData = {
        '#0','②','(f) Face mill','Create datum surface; bulk pocket removal';
        '#1','⑤','(c) Endmill','Machine bottom-right step (20×13 mm)';
        '#2','①','(d) Drill','Drill φ10 through-hole (upper)';
        '#3','③','(d) Drill','Drill φ6.5 hole on pocket floor';
        '#4','④','(c) Endmill','Machine curved contour (R5.5, R3.1)';
        '#5','④','(b) Grinding','Finish-grind curves for accuracy'};

    uitable(tab,'Position',[20 400 500 240],...
        'Data', procData,...
        'ColumnName',{'Step','Part','Tool','Description'},...
        'ColumnWidth',{50,50,110,250},...
        'FontSize',11,'RowStriping','on');

    % Step slider
    uilabel(tab,'Position',[20 365 200 25],...
        'Text','Machining Step:','FontSize',12,'FontWeight','bold');
    sld = uislider(tab,'Position',[150 378 370 3],...
        'Limits',[0 6],'Value',0,'MajorTicks',0:6,...
        'MajorTickLabels',{'Raw','#0','#1','#2','#3','#4','#5'});

    lblStep = uilabel(tab,'Position',[20 330 500 28],...
        'Text','Raw material block (130×30×90 mm)',...
        'FontSize',13,'FontWeight','bold','FontColor',[0.8 0.15 0.1]);

    % Animate button
    btnAnim = uibutton(tab,'Position',[20 290 130 30],...
        'Text','▶ Animate All','FontSize',12,'FontWeight','bold',...
        'BackgroundColor',[0.18 0.55 0.34],'FontColor','w');

    btnReset = uibutton(tab,'Position',[160 290 100 30],...
        'Text','↺ Reset','FontSize',12,'FontWeight','bold',...
        'BackgroundColor',[0.7 0.2 0.2],'FontColor','w');

    % 3D Part axes
    ax3d = uiaxes(tab,'Position',[540 10 700 630]);
    title(ax3d,'3D Part Visualization','FontSize',14);

    sld.ValueChangedFcn = @(~,~) draw3DPartV2(round(sld.Value), ax3d, lblStep, 1.0);
    btnReset.ButtonPushedFcn = @(~,~) resetPart(sld, ax3d, lblStep);
    btnAnim.ButtonPushedFcn  = @(~,~) animateAll(sld, ax3d, lblStep, btnAnim);

    draw3DPartV2(0, ax3d, lblStep, 1.0);
end

function resetPart(sld, ax3d, lblStep)
    sld.Value = 0;
    draw3DPartV2(0, ax3d, lblStep, 1.0);
end

function animateAll(sld, ax3d, lblStep, btn)
    btn.Enable = 'off';
    btn.Text = '⏳ Running...';
    for s = 0:6
        nFrames = 15;
        for fr = 1:nFrames
            progress = fr / nFrames;
            draw3DPartV2(s, ax3d, lblStep, progress);
            % Rotate view slowly
            az = 135 + s*15 + fr*0.5;
            el = 25 + 5*sin(s*0.8 + fr*0.1);
            view(ax3d, az, el);
            drawnow;
            pause(0.04);
        end
        sld.Value = s;
        pause(0.3);
    end
    btn.Enable = 'on';
    btn.Text = '▶ Animate All';
end

function draw3DPartV2(step, ax, lblStep, progress)
    cla(ax); hold(ax,'on');
    view(ax, 135, 25); grid(ax,'on');
    xlabel(ax,'X [mm]'); ylabel(ax,'Y [mm]'); zlabel(ax,'Z [mm]');
    light(ax,'Position',[200 -100 200]);
    lighting(ax,'gouraud');

    stepDescs = {'Raw material block (130×30×90 mm)',...
        '#0: Face mill pocket ② — (f) Face mill',...
        '#1: Endmill step ⑤ — (c) Endmill',...
        '#2: Drill φ10 hole ① — (d) Drill',...
        '#3: Drill φ6.5 hole ③ — (d) Drill',...
        '#4: Endmill contour ④ — (c) Endmill',...
        '#5: Grind contour ④ — (b) Grinding'};
    lblStep.Text = stepDescs{step+1};

    D = 30; % depth (Y)
    sc = [0.65 0.75 0.88]; % solid color

    if step == 0
        % Raw block 130×30×90
        drawBox3D(ax,[0 0 0],[130 D 90],[0.75 0.78 0.82],0.6);
        % Dimension annotations
        text(ax,65,-5,0,'130 mm','FontSize',9,'HorizontalAlignment','center','Color',[0.3 0.3 0.3]);
        text(ax,-5,15,45,'90 mm','FontSize',9,'Rotation',90,'Color',[0.3 0.3 0.3]);
    else
        % ---- Solid parts (always present after step 0) ----
        drawBox3D(ax,[0 0 0],[37 D 90],sc,0.6);        % Left column
        drawBox3D(ax,[90 0 65],[40 D 25],sc,0.6);       % Right upper block
        drawBox3D(ax,[37 0 65],[53 D 25],sc,0.6);       % Top bar over pocket

        if step < 2
            drawBox3D(ax,[37 0 0],[93 D 25],sc,0.6);    % Full bottom bar
        else
            drawBox3D(ax,[37 0 0],[73 D 25],sc,0.6);    % Bottom bar minus step
            drawBox3D(ax,[110 0 13],[20 D 12],sc,0.6);   % Step shelf
        end

        % ---- Step-specific removed material (red tint, animated) ----
        % #0 Pocket ② removal
        if step == 1
            pocketH = 40 * progress;
            drawBox3D(ax,[37 0 25],[73 D pocketH],[1 0.55 0.55],0.3);
            % Tool: Face mill above pocket
            toolX = 37 + 73*progress;
            drawBox3D(ax,[toolX-8 5 65+2],[16 20 5],[0.85 0.3 0.3],0.8);
            % Spindle
            drawBox3D(ax,[toolX-2 12 70],[4 6 15],[0.5 0.5 0.5],0.8);
        end

        % #1 Step ⑤ removal
        if step == 2
            stepW = 20 * progress;
            drawBox3D(ax,[130-stepW 0 0],[stepW D 13],[0.5 1 0.55],0.35);
            % Endmill tool
            toolZ = 13 * progress;
            drawBox3D(ax,[125 8 toolZ],[3 14 20],[0.85 0.3 0.3],0.8);
        end

        % #2 Drill φ10 hole ①
        if step >= 3
            [cx2,cy2,cz2] = cylinder(5, 30);
            cz2 = cz2 * D;
            % Hole oriented along Y axis through the part
            surf(ax, cx2+23, cz2, cy2*0+76,'FaceColor',[0.25 0.45 0.85],...
                'EdgeColor','none','FaceAlpha',0.7);
            % Top cap
            fill3(ax, 5*cos(linspace(0,2*pi,30))+23,...
                     D*ones(1,30),...
                     5*sin(linspace(0,2*pi,30))+76,...
                     [0.25 0.45 0.85],'FaceAlpha',0.5,'EdgeColor','none');
            if step == 3
                % Drill bit animation
                drillY = D * (1 - progress);
                drawBox3D(ax,[21 drillY 74],[4 2 4],[0.85 0.3 0.3],0.9);
                drawBox3D(ax,[22 drillY+2 75],[2 15 2],[0.5 0.5 0.5],0.9);
            end
        end

        % #3 Drill φ6.5 hole ③
        if step >= 4
            [cx3,cy3,cz3] = cylinder(3.25, 30);
            cz3 = cz3 * D;
            surf(ax, cx3+65, cz3, cy3*0+25,'FaceColor',[0.9 0.35 0.35],...
                'EdgeColor','none','FaceAlpha',0.7);
            if step == 4
                drillY = D * (1 - progress);
                drawBox3D(ax,[63.5 drillY 23.5],[3 2 3],[0.85 0.3 0.3],0.9);
                drawBox3D(ax,[64 drillY+2 24],[2 15 2],[0.5 0.5 0.5],0.9);
            end
        end

        % #4 Curved contour ④ (R5.5 fillet at pocket corner x=37, z=65)
        if step >= 5
            th = linspace(0, pi/2, 40);
            col4 = [0.6 0.3 0.8];
            if step == 6; col4 = [1 0.85 0.2]; end % gold after grinding
            nTh = min(length(th)-1, round((length(th)-1)*progress));
            if step > 5; nTh = length(th)-1; end
            for k = 1:nTh
                x1 = 37 + 5.5*cos(th(k));   z1 = 65 - 5.5 + 5.5*sin(th(k));
                x2 = 37 + 5.5*cos(th(k+1)); z2 = 65 - 5.5 + 5.5*sin(th(k+1));
                patch(ax,[x1 x2 x2 x1],[0 0 D D],[z1 z2 z2 z1],...
                    col4,'FaceAlpha',0.6,'EdgeColor','none');
            end
            if step == 5
                % Ball-end endmill
                tPos = th(max(1,nTh));
                ex = 37 + 5.5*cos(tPos); ez = 65-5.5+5.5*sin(tPos);
                drawBox3D(ax,[ex-1.5 10 ez-1.5],[3 10 3],[0.85 0.3 0.3],0.9);
            end
            if step == 6
                % Grinding wheel
                tPos = th(max(1,nTh));
                ex = 37+5.5*cos(tPos); ez = 65-5.5+5.5*sin(tPos);
                [gx,gy,gz] = cylinder(6,30);
                gz = gz*8 + 8;
                surf(ax,gx+ex,gz,gy*6+ez,'FaceColor',[0.9 0.7 0.2],...
                    'EdgeColor','none','FaceAlpha',0.6);
            end
        end
    end

    % Feature labels (always show)
    if step >= 1
        text(ax,23,D+3,76,'① φ10','FontSize',10,'FontWeight','bold','Color',[0.2 0.4 0.9]);
        text(ax,70,D+3,45,'② Pocket','FontSize',10,'FontWeight','bold','Color',[0.9 0.5 0.1]);
        text(ax,65,D+3,20,'③ φ6.5','FontSize',10,'FontWeight','bold','Color',[0.9 0.2 0.2]);
        text(ax,30,D+3,62,'④ R5.5','FontSize',10,'FontWeight','bold','Color',[0.5 0.2 0.7]);
        text(ax,120,D+3,6,'⑤ Step','FontSize',10,'FontWeight','bold','Color',[0.1 0.6 0.2]);
    end

    title(ax, sprintf('3D Part — Step %d of 5', min(step,5)),'FontSize',14);
    set(ax,'XLim',[-10 150],'YLim',[-10 50],'ZLim',[-10 100]);
    hold(ax,'off');
end

%% ========================================================================
%  Helper: Draw 3D Box
%% ========================================================================
function drawBox3D(ax, origin, sz, col, alpha)
    x0=origin(1); y0=origin(2); z0=origin(3);
    dx=sz(1); dy=sz(2); dz=sz(3);
    verts = [x0 y0 z0; x0+dx y0 z0; x0+dx y0+dy z0; x0 y0+dy z0;
             x0 y0 z0+dz; x0+dx y0 z0+dz; x0+dx y0+dy z0+dz; x0 y0+dy z0+dz];
    faces = [1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8; 1 2 3 4; 5 6 7 8];
    patch(ax,'Vertices',verts,'Faces',faces,...
        'FaceColor',col,'FaceAlpha',alpha,'EdgeColor','k','LineWidth',0.5);
end
