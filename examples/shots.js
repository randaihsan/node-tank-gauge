(function () {
    var extra = [
        { label: 'Temp', value: '31.4 °C' },
        { label: 'Density', value: '0.84' },
        { label: 'Flow', value: '12 m³/h' },
        { label: 'Press', value: '1.2 bar' },
        { label: 'Source', value: 'PLC-02' },
    ];
    var trend = [42, 44, 43, 47, 52, 55, 54, 58, 61, 60, 64, 66];

    function themeScene(theme, darkMode) {
        return [
            { title: 'Tank 01', product: 'Diesel', maxCapacity: 5000, value: 3250, theme: theme, darkMode: darkMode, color: '#38bdf8', status: 'idle', showLevelValue: true },
            { title: 'Tank 02', product: 'Crude Oil', maxCapacity: 5000, value: 2300, theme: theme, darkMode: darkMode, color: '#f59e0b', status: 'filling', showInlet: true, inletStatus: 'flowing', inletLabel: 'IN', showLevelValue: true },
            { title: 'Tank 03', product: 'Water', maxCapacity: 5000, value: 4100, theme: theme, darkMode: darkMode, color: '#22c55e', status: 'distribution', rulerPosition: 'left', showOutlet: true, outletStatus: 'flowing', outletLabel: 'OUT', showLevelValue: true },
        ];
    }

    window.TANK_SCENES = {
        'theme-2d': { tanks: themeScene('2d', false) },
        'theme-cylinder': { tanks: themeScene('cylinder', false) },
        'theme-industrial': { tanks: themeScene('industrial', false) },
        'industrial-dark': { dark: true, tanks: themeScene('industrial', true) },
        'states': {
            tanks: [
                { title: 'Filling', product: 'Diesel', maxCapacity: 1000, value: 450, status: 'filling', color: '#38bdf8' },
                { title: 'Discharging', product: 'Diesel', maxCapacity: 1000, value: 700, status: 'distribution', color: '#38bdf8' },
                { title: 'High Alarm', product: 'Diesel', maxCapacity: 1000, value: 930, status: 'filling', color: '#38bdf8', hhAlarmValue: 900, hAlarmValue: 800, lAlarmValue: 200, llAlarmValue: 100 },
                { title: 'Maintenance', product: 'Diesel', maxCapacity: 1000, value: 300, status: 'out-service', color: '#38bdf8' },
                { title: 'Locked', product: 'Diesel', maxCapacity: 1000, value: 550, status: 'restricted', color: '#38bdf8' },
            ],
        },
        'layout-options': {
            tanks: [
                { title: 'Ruler Inside', product: 'Water', maxCapacity: 2000, value: 1200, theme: 'cylinder', color: '#22c55e', rulerPosition: 'inside', status: 'idle' },
                { title: 'Bit Alarms', product: 'Solvent', maxCapacity: 2000, value: 1750, theme: '2d', color: '#a855f7', alarmMode: 'bit', hAlarm: true, status: 'idle', rulerPosition: 'left' },
                { title: 'Extra Info', product: 'Crude Oil', maxCapacity: 2000, value: 1320, theme: 'industrial', color: '#f59e0b', status: 'filling', showExtraInfo: true, extraData: extra, history: trend, showInlet: true, inletStatus: 'flowing', showOutlet: true, outletStatus: 'closed' },
                { title: 'No Card', product: 'Water', maxCapacity: 2000, value: 900, theme: 'industrial', color: '#38bdf8', showCard: false, showStairs: false, status: 'idle', showLevelValue: true },
            ],
        },
    };

    window.renderTankScene = function (name, host) {
        var scene = window.TANK_SCENES[name];
        host.innerHTML = '';
        host.className = 'scene' + (scene.dark ? ' scene-dark' : '');
        return scene.tanks.map(function (config) {
            var cell = document.createElement('div');
            cell.className = 'cell';
            host.appendChild(cell);
            return new TankGauge(cell, Object.assign({ alarmSound: false }, config));
        });
    };
})();
