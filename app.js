// ===== MAP INIT =====
const TILES = {
    street: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
    satellite: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
    dark: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
    terrain: 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png',
};

const map = L.map('map', { zoomControl: false, center: [20, 0], zoom: 3 });
let currentTileLayer = L.tileLayer(TILES.street, { attribution: '© OpenStreetMap' }).addTo(map);
let routeControl = null;
let userMarker = null;
let savedPlaces = JSON.parse(localStorage.getItem('mapai_saved') || '[]');
let clickedLatLng = null;

// ===== SPLASH =====
window.addEventListener('load', () => {
    setTimeout(() => {
        document.getElementById('splash-screen').style.opacity = '0';
        document.getElementById('splash-screen').style.transition = 'opacity 0.5s ease';
        setTimeout(() => {
            document.getElementById('splash-screen').classList.add('hidden');
            document.getElementById('app').classList.remove('hidden');
        }, 500);
    }, 2000);
});

// ===== SIDEBAR TOGGLE =====
function toggleSidebar() {
    document.getElementById('sidebar').classList.toggle('open');
}
document.getElementById('sidebar-toggle').addEventListener('click', toggleSidebar);
document.getElementById('sidebar-toggle-map').addEventListener('click', toggleSidebar);

// ===== COLLAPSE SECTIONS =====
document.querySelectorAll('.collapse-btn').forEach(btn => {
    btn.addEventListener('click', () => {
        const target = document.getElementById(btn.dataset.target);
        target.classList.toggle('hidden');
        btn.classList.toggle('collapsed');
    });
});

// ===== LAYER SWITCHER =====
document.querySelectorAll('input[name="layer"]').forEach(radio => {
    radio.addEventListener('change', () => {
        map.removeLayer(currentTileLayer);
        currentTileLayer = L.tileLayer(
            TILES[radio.value],
            { attribution: '© OpenStreetMap', maxZoom: 19 }
        ).addTo(map);
    });
});

// ===== FAB CONTROLS =====
document.getElementById('zoom-in-btn').addEventListener('click', () => map.zoomIn());
document.getElementById('zoom-out-btn').addEventListener('click', () => map.zoomOut());
document.getElementById('fullscreen-btn').addEventListener('click', () => {
    if (!document.fullscreenElement) document.documentElement.requestFullscreen();
    else document.exitFullscreen();
});

// ===== GEOLOCATION =====
document.getElementById('locate-me-btn').addEventListener('click', () => {
    if (!navigator.geolocation) return alert('Geolocation not supported.');
    navigator.geolocation.getCurrentPosition(pos => {
        const { latitude: lat, longitude: lng } = pos.coords;
        map.setView([lat, lng], 15);
        if (userMarker) map.removeLayer(userMarker);
        userMarker = L.circleMarker([lat, lng], {
            radius: 10, fillColor: '#6e40c9', color: '#fff',
            weight: 3, opacity: 1, fillOpacity: 1
        }).addTo(map).bindPopup('<b>📍 You are here</b>').openPopup();
        updateCoords(lat, lng);
        fetchWeather(lat, lng);
    }, () => alert('Unable to get your location.'));
});

// ===== COORDINATES DISPLAY =====
map.on('mousemove', e => updateCoords(e.latlng.lat, e.latlng.lng));
function updateCoords(lat, lng) {
    document.getElementById('lat-display').textContent = lat.toFixed(5);
    document.getElementById('lng-display').textContent = lng.toFixed(5);
}

// ===== SEARCH =====
const searchInput = document.getElementById('search-input');
const searchResults = document.getElementById('search-results');
const searchClear = document.getElementById('search-clear');
let searchTimeout;

searchInput.addEventListener('input', () => {
    const q = searchInput.value.trim();
    searchClear.classList.toggle('hidden', !q);
    clearTimeout(searchTimeout);
    if (q.length < 3) { searchResults.classList.add('hidden'); return; }
    searchTimeout = setTimeout(() => doSearch(q), 400);
});

searchClear.addEventListener('click', () => {
    searchInput.value = '';
    searchClear.classList.add('hidden');
    searchResults.classList.add('hidden');
});

async function doSearch(q) {
    try {
        const res = await fetch(`https://nominatim.openstreetmap.org/search?q=${encodeURIComponent(q)}&format=json&limit=5`);
        const data = await res.json();
        renderSearchResults(data);
    } catch { searchResults.classList.add('hidden'); }
}

function renderSearchResults(results) {
    if (!results.length) { searchResults.innerHTML = '<div class="search-result-item"><i class="fa-solid fa-circle-info"></i> No results found</div>'; searchResults.classList.remove('hidden'); return; }
    searchResults.innerHTML = results.map(r => `
    <div class="search-result-item" data-lat="${r.lat}" data-lng="${r.lon}" data-name="${r.display_name}">
      <i class="fa-solid fa-location-dot"></i>
      <span>${r.display_name}</span>
    </div>`).join('');
    searchResults.classList.remove('hidden');
    searchResults.querySelectorAll('.search-result-item').forEach(item => {
        item.addEventListener('click', () => {
            const lat = parseFloat(item.dataset.lat), lng = parseFloat(item.dataset.lng);
            map.setView([lat, lng], 14);
            searchInput.value = item.dataset.name.split(',')[0];
            searchResults.classList.add('hidden');
            showLocationPanel(lat, lng, item.dataset.name);
        });
    });
}

// ===== MAP CLICK =====
map.on('click', async e => {
    const { lat, lng } = e.latlng;
    clickedLatLng = { lat, lng };
    updateCoords(lat, lng);
    try {
        const res = await fetch(`https://nominatim.openstreetmap.org/reverse?lat=${lat}&lon=${lng}&format=json`);
        const data = await res.json();
        showLocationPanel(lat, lng, data.display_name || `${lat.toFixed(4)}, ${lng.toFixed(4)}`);
    } catch {
        showLocationPanel(lat, lng, `${lat.toFixed(4)}, ${lng.toFixed(4)}`);
    }
});

// ===== LOCATION PANEL =====
function showLocationPanel(lat, lng, name) {
    const short = name.split(',').slice(0, 2).join(',');
    const rest = name.split(',').slice(2).join(',').trim();
    document.getElementById('panel-content').innerHTML = `
    <div class="panel-title">📍 ${short}</div>
    <div class="panel-subtitle">${rest || `${lat.toFixed(5)}, ${lng.toFixed(5)}`}</div>
    <div class="panel-actions">
      <button class="panel-action-btn" onclick="setRouteFrom(${lat},${lng},'${short}')"><i class="fa-solid fa-play"></i> Set as Start</button>
      <button class="panel-action-btn" onclick="setRouteTo(${lat},${lng},'${short}')"><i class="fa-solid fa-flag-checkered"></i> Set as End</button>
      <button class="panel-action-btn" onclick="savePlace(${lat},${lng},'${short}')"><i class="fa-solid fa-bookmark"></i> Save Place</button>
    </div>
    <div class="panel-ai-insight"><i class="fa-solid fa-robot"></i><span id="panel-ai-text">🤖 Generating AI insight...</span></div>`;
    document.getElementById('location-panel').classList.remove('hidden');
    generateLocationInsight(lat, lng, short);
}

document.getElementById('close-panel').addEventListener('click', () => {
    document.getElementById('location-panel').classList.add('hidden');
});

function setRouteFrom(lat, lng, name) {
    document.getElementById('route-from').value = name;
    document.getElementById('route-from').dataset.lat = lat;
    document.getElementById('route-from').dataset.lng = lng;
    document.getElementById('location-panel').classList.add('hidden');
}

function setRouteTo(lat, lng, name) {
    document.getElementById('route-to').value = name;
    document.getElementById('route-to').dataset.lat = lat;
    document.getElementById('route-to').dataset.lng = lng;
    document.getElementById('location-panel').classList.add('hidden');
}

function savePlace(lat, lng, name) {
    const place = { lat, lng, name, id: Date.now() };
    savedPlaces.push(place);
    localStorage.setItem('mapai_saved', JSON.stringify(savedPlaces));
    renderSavedPlaces();
    showAIToast(`"${name}" saved to your places! ✅`);
}

// ===== SAVED PLACES =====
function renderSavedPlaces() {
    const list = document.getElementById('saved-places-list');
    if (!savedPlaces.length) { list.innerHTML = '<p class="empty-state">No saved places yet.<br/>Click on the map and save a location!</p>'; return; }
    list.innerHTML = savedPlaces.map(p => `
    <div class="saved-place-item" data-id="${p.id}">
      <i class="fa-solid fa-location-dot sp-icon"></i>
      <span class="sp-name">${p.name}</span>
      <i class="fa-solid fa-trash sp-delete" onclick="deletePlace(${p.id}, event)"></i>
    </div>`).join('');
    list.querySelectorAll('.saved-place-item').forEach(item => {
        item.addEventListener('click', () => {
            const p = savedPlaces.find(x => x.id === parseInt(item.dataset.id));
            if (p) map.setView([p.lat, p.lng], 14);
        });
    });
}
function deletePlace(id, e) {
    e.stopPropagation();
    savedPlaces = savedPlaces.filter(p => p.id !== id);
    localStorage.setItem('mapai_saved', JSON.stringify(savedPlaces));
    renderSavedPlaces();
}
renderSavedPlaces();

// ===== ROUTE PLANNER =====
const transportSpeeds = { car: 60, bike: 20, walk: 5 };
let activeMode = 'car';
document.querySelectorAll('.mode-btn').forEach(btn => {
    btn.addEventListener('click', () => {
        document.querySelectorAll('.mode-btn').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        activeMode = btn.dataset.mode;
    });
});

document.getElementById('get-route-btn').addEventListener('click', async () => {
    const fromEl = document.getElementById('route-from');
    const toEl = document.getElementById('route-to');
    const fromTxt = fromEl.value.trim(), toTxt = toEl.value.trim();
    if (!fromTxt || !toTxt) { alert('Please enter both start and destination.'); return; }

    let fromCoords = fromEl.dataset.lat ? [parseFloat(fromEl.dataset.lat), parseFloat(fromEl.dataset.lng)] : await geocode(fromTxt);
    let toCoords = toEl.dataset.lat ? [parseFloat(toEl.dataset.lat), parseFloat(toEl.dataset.lng)] : await geocode(toTxt);

    if (!fromCoords || !toCoords) { alert('Could not find one of the locations.'); return; }

    if (routeControl) map.removeControl(routeControl);
    routeControl = L.Routing.control({
        waypoints: [L.latLng(...fromCoords), L.latLng(...toCoords)],
        routeWhileDragging: false,
        addWaypoints: false,
        show: false,
        lineOptions: { styles: [{ color: '#8b5cf6', weight: 5, opacity: 0.9 }] },
        createMarker: (i, wp) => L.marker(wp.latLng, {
            icon: L.divIcon({ html: `<div style="background:${i === 0 ? '#22c55e' : '#ef4444'};width:14px;height:14px;border-radius:50%;border:2px solid #fff;"></div>`, iconSize: [14, 14], className: '' })
        })
    }).addTo(map);

    routeControl.on('routesfound', e => {
        const r = e.routes[0].summary;
        const dist = (r.totalDistance / 1000).toFixed(1);
        const speed = transportSpeeds[activeMode];
        const mins = Math.round((r.totalDistance / 1000) / speed * 60);
        const hrs = Math.floor(mins / 60), remMins = mins % 60;
        const timeStr = hrs > 0 ? `${hrs}h ${remMins}m` : `${mins} min`;
        document.getElementById('route-info').innerHTML = `
      <div>📏 <b>${dist} km</b> &nbsp;·&nbsp; ⏱️ <b>${timeStr}</b></div>
      <div style="margin-top:6px;font-size:12px;">Mode: ${activeMode} · AI suggests: ${getRouteTip(dist, mins)}</div>`;
        document.getElementById('route-info').classList.remove('hidden');
        showAIToast(`Route found! ${dist}km, ~${timeStr}. ${getRouteTip(dist, mins)}`);
    });
});

async function geocode(q) {
    try {
        const res = await fetch(`https://nominatim.openstreetmap.org/search?q=${encodeURIComponent(q)}&format=json&limit=1`);
        const d = await res.json();
        return d.length ? [parseFloat(d[0].lat), parseFloat(d[0].lon)] : null;
    } catch { return null; }
}

function getRouteTip(dist, mins) {
    if (dist < 1) return '🚶 Walking is best for this short trip!';
    if (dist < 5) return '🚲 Cycling is eco-friendly for this distance!';
    if (mins > 60) return '☕ Long trip – plan a break!';
    return '🚗 Drive safely and enjoy the journey!';
}

// ===== WEATHER =====
async function fetchWeather(lat, lng) {
    try {
        const url = `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lng}&current_weather=true`;
        const res = await fetch(url);
        const data = await res.json();
        const w = data.current_weather;
        document.getElementById('weather-temp').textContent = `${Math.round(w.temperature)}°C`;
        const icons = { 0: '☀️', 1: '🌤️', 2: '⛅', 3: '☁️', 45: '🌫️', 48: '🌫️', 51: '🌦️', 61: '🌧️', 71: '❄️', 80: '🌦️', 95: '⛈️' };
        const descs = { 0: 'Clear Sky', 1: 'Mainly Clear', 2: 'Partly Cloudy', 3: 'Overcast', 45: 'Foggy', 51: 'Drizzle', 61: 'Rainy', 71: 'Snowy', 80: 'Showers', 95: 'Thunderstorm' };
        const code = w.weathercode;
        const iconEl = document.querySelector('.weather-icon');
        iconEl.innerHTML = icons[code] || '🌡️';
        iconEl.style.fontSize = '22px';
        document.getElementById('weather-desc').textContent = descs[code] || 'Unknown';
    } catch { document.getElementById('weather-desc').textContent = 'Unavailable'; }
}
fetchWeather(20, 0);

// ===== AI ASSISTANT =====
const aiResponses = {
    restaurant: ["🍽️ Based on this area, look for local eateries on the main streets. Popular cuisines nearby often include regional specialties. I recommend exploring side streets for authentic spots!", "🌟 Great dining areas are usually near town centers. Try filtering by cuisine type on the map for best results!"],
    hospital: ["🏥 For medical emergencies, always call local emergency services first. I can help you navigate to the nearest hospital once you share your location!", "⚕️ Hospitals are usually marked in red on maps. Enable the satellite view to spot large building complexes easily."],
    coffee: ["☕ Coffee shops tend to cluster near offices and universities. Morning hours (7-10am) are busiest. Try exploring pedestrian zones!", "🫖 Look for café districts in the older parts of cities — they're usually the most charming spots!"],
    attraction: ["🏛️ Tourist attractions often have parking and public transit options. Weekday mornings offer the best experience with fewer crowds!", "🗺️ I suggest planning your attractions by proximity to save travel time. Group nearby spots for efficient sightseeing!"],
    route: ["🛣️ The fastest route isn't always the best! Scenic routes often reveal hidden gems.", "🚗 Consider traffic patterns: avoid rush hours (8-9am, 5-7pm) for a smoother drive."],
    default: ["🗺️ Interesting! I'm analyzing the map data around this area. Explore by zooming in for more detail!", "🤖 Great question! Try clicking on specific locations to get AI-powered insights about any place on the map.", "📍 I can help with routes, nearby places, or insights about any location. What would you like to explore?"]
};

function getAIResponse(msg) {
    const m = msg.toLowerCase();
    if (m.includes('restaurant') || m.includes('food') || m.includes('eat') || m.includes('dining')) return pick(aiResponses.restaurant);
    if (m.includes('hospital') || m.includes('doctor') || m.includes('medical')) return pick(aiResponses.hospital);
    if (m.includes('coffee') || m.includes('café') || m.includes('cafe')) return pick(aiResponses.coffee);
    if (m.includes('attraction') || m.includes('tourist') || m.includes('sightseeing') || m.includes('visit')) return pick(aiResponses.attraction);
    if (m.includes('route') || m.includes('direction') || m.includes('drive') || m.includes('navigate')) return pick(aiResponses.route);
    return pick(aiResponses.default);
}
function pick(arr) { return arr[Math.floor(Math.random() * arr.length)]; }

function addAIMessage(text, isUser = false) {
    const chat = document.getElementById('ai-chat');
    const div = document.createElement('div');
    div.className = `ai-message ${isUser ? 'user' : 'bot'}`;
    div.innerHTML = isUser
        ? `<div class="ai-bubble">${text}</div>`
        : `<div class="ai-avatar"><i class="fa-solid fa-robot"></i></div><div class="ai-bubble">${text}</div>`;
    chat.appendChild(div);
    chat.scrollTop = chat.scrollHeight;
}

function showTyping() {
    const chat = document.getElementById('ai-chat');
    const div = document.createElement('div');
    div.className = 'ai-message bot ai-typing';
    div.id = 'typing-indicator';
    div.innerHTML = `<div class="ai-avatar"><i class="fa-solid fa-robot"></i></div><div class="ai-bubble"><span class="typing-dot"></span><span class="typing-dot"></span><span class="typing-dot"></span></div>`;
    chat.appendChild(div);
    chat.scrollTop = chat.scrollHeight;
}

function removeTyping() {
    document.getElementById('typing-indicator')?.remove();
}

function sendAIMessage(msg) {
    if (!msg.trim()) return;
    addAIMessage(msg, true);
    document.getElementById('ai-input').value = '';
    showTyping();
    setTimeout(() => {
        removeTyping();
        addAIMessage(getAIResponse(msg));
    }, 900 + Math.random() * 600);
}

document.getElementById('ai-send').addEventListener('click', () => sendAIMessage(document.getElementById('ai-input').value));
document.getElementById('ai-input').addEventListener('keydown', e => { if (e.key === 'Enter') sendAIMessage(e.target.value); });
document.querySelectorAll('.quick-prompt').forEach(btn => {
    btn.addEventListener('click', () => sendAIMessage(btn.dataset.prompt));
});

// ===== AI LOCATION INSIGHT =====
const locationInsights = [
    "This area has high pedestrian activity. Great for exploration on foot! 🚶",
    "Historically significant region with rich cultural heritage nearby. 🏛️",
    "Well-connected transport hub — buses and trains accessible within walking distance. 🚌",
    "Popular residential area with good schools and parks nearby. 🌳",
    "Commercial zone — expect higher traffic during business hours. 🏙️",
    "Near a waterfront or natural landmark — great for outdoor activities! 🏞️",
    "Mixed-use neighborhood with a blend of shops, cafés, and offices. ☕",
];
function generateLocationInsight(lat, lng, name) {
    setTimeout(() => {
        const el = document.getElementById('panel-ai-text');
        if (el) el.textContent = locationInsights[Math.floor(Math.random() * locationInsights.length)];
    }, 800);
}

// ===== AI TOAST =====
function showAIToast(msg) {
    document.getElementById('toast-message').textContent = msg;
    const toast = document.getElementById('ai-insight-toast');
    toast.classList.remove('hidden');
    clearTimeout(window._toastTimer);
    window._toastTimer = setTimeout(() => toast.classList.add('hidden'), 5000);
}
document.getElementById('close-toast').addEventListener('click', () => document.getElementById('ai-insight-toast').classList.add('hidden'));

// ===== PERIODIC AI INSIGHT =====
let insightShown = false;
map.on('moveend', () => {
    if (!insightShown) return;
    const center = map.getCenter();
    fetchWeather(center.lat, center.lng);
});
map.on('zoomend', () => {
    if (map.getZoom() > 10 && !insightShown) {
        insightShown = true;
        setTimeout(() => showAIToast("🤖 Tip: Click anywhere on the map to get AI-powered location insights!"), 1500);
    }
});
