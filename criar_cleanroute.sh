#!/bin/bash

# -----------------------------
# Script para criar projeto CleanRoute
# Backend + Web + Mobile
# -----------------------------

echo "Criando pastas do projeto..."
mkdir -p CleanRoute/backend/src/{controllers,routes,services}
mkdir -p CleanRoute/web/src/{pages,components,services}
mkdir -p CleanRoute/mobile/src/{screens,components,services}

echo "Criando arquivos essenciais..."

# Backend
cat > CleanRoute/backend/package.json <<EOL
{
  "name": "backend",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": {
    "dev": "nodemon server.js"
  },
  "dependencies": {
    "axios": "^1.6.0",
    "bcrypt": "^5.1.0",
    "cors": "^2.8.5",
    "dotenv": "^16.3.1",
    "express": "^4.18.2",
    "jsonwebtoken": "^9.0.0",
    "pg": "^8.11.1"
  },
  "devDependencies": {
    "nodemon": "^3.0.2"
  }
}
EOL

cat > CleanRoute/backend/.env.example <<EOL
PORT=5000
DATABASE_URL=postgres://usuario:senha@localhost:5432/cleanroute
JWT_SECRET=algumsegredoforte
ORS_KEY=SUA_CHAVE_OPENROUTESERVICE
EOL

cat > CleanRoute/backend/server.js <<EOL
import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
dotenv.config();

const app = express();
app.use(cors());
app.use(express.json());

app.get('/', (req, res) => res.send('Backend CleanRoute funcionando!'));

app.listen(process.env.PORT || 5000, () => {
  console.log('Servidor rodando na porta', process.env.PORT || 5000);
});
EOL

cat > CleanRoute/backend/src/services/ors.js <<EOL
import axios from "axios";
const ORS_KEY = process.env.ORS_KEY;

export async function geocode(endereco) {
  const resp = await axios.get("https://api.openrouteservice.org/geocode/search", {
    params: { api_key: ORS_KEY, text: endereco, size: 1 }
  });
  const [lng, lat] = resp.data.features[0].geometry.coordinates;
  return { lat, lng };
}

export async function rota(origem, destino) {
  const body = { coordinates: [[origem.lng, origem.lat],[destino.lng, destino.lat]] };
  const resp = await axios.post("https://api.openrouteservice.org/v2/directions/driving-car", body, {
    headers: { Authorization: ORS_KEY }
  });
  const info = resp.data.features[0].properties.summary;
  return { distancia_km: info.distance/1000, tempo_min: Math.round(info.duration/60) };
}

export async function otimizar(coordenadas) {
  const jobs = coordenadas.map((c,i)=>({id:i+1, location:[c.lng,c.lat]}));
  const body = { jobs, vehicles:[{id:1, start:[coordenadas[0].lng, coordenadas[0].lat]}] };
  const resp = await axios.post("https://api.openrouteservice.org/optimization", body, {
    headers: { Authorization: ORS_KEY, "Content-Type":"application/json" }
  });
  return resp.data.routes[0].steps.map(step=>step.job).filter(o=>o>0);
}
EOL

# Web
cat > CleanRoute/web/package.json <<EOL
{
  "name": "web",
  "version": "1.0.0",
  "private": true,
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.16.0",
    "axios": "^1.6.0"
  },
  "scripts": {
    "start": "react-scripts start"
  }
}
EOL

cat > CleanRoute/web/src/services/api.js <<EOL
import axios from 'axios';
const API_URL = 'http://localhost:5000';
export default axios.create({ baseURL: API_URL });
EOL

# Mobile
cat > CleanRoute/mobile/package.json <<EOL
{
  "name": "mobile",
  "version": "1.0.0",
  "private": true,
  "main": "node_modules/expo/AppEntry.js",
  "scripts": {
    "start": "expo start"
  },
  "dependencies": {
    "expo": "~50.0.13",
    "react": "18.2.0",
    "react-native": "0.72.4",
    "axios": "^1.6.0"
  }
}
EOL

cat > CleanRoute/mobile/src/services/api.js <<EOL
import axios from 'axios';
const API_URL = 'http://localhost:5000';
export default axios.create({ baseURL: API_URL });
EOL

cat > CleanRoute/README.md <<EOL
# CleanRoute

Aplicativo completo para roteirização de empresa de House Cleaning.

## Backend
1. cd backend
2. npm install
3. cp .env.example .env
4. Preencher .env com ORS_KEY, DATABASE_URL e JWT_SECRET
5. npm run dev

## Web
1. cd web
2. npm install
3. npm start

## Mobile
1. cd mobile
2. npm install
3. npx expo start
EOL

echo "Projeto CleanRoute criado com sucesso!"
echo "Agora você pode abrir a pasta CleanRoute e começar a instalar dependências."
