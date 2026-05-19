// server.js
const express = require('express');
const cors    = require('cors');
require('dotenv').config();

const app  = express();
const PORT = process.env.PORT || 3000;
const PSWD = process.env.DB_PASSWORD || 3000;


console.log("DB PASSWORD",PSWD);


app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ── Route registration via factory ────────────────────────────────────────────
const crud = require('./helpers/crudFactory');

app.use('/api/emp',       crud('emp',       ['name'],                              ['name']));
app.use('/api/client',    crud('client',    ['name'],                              ['name']));
app.use('/api/products',  crud('products',  ['name'],                              ['name']));
app.use('/api/bags',      crud('bags',      ['p_no','cl_id','karat','colour','size','item_name'], ['item_name']));
app.use('/api/diamonds',  crud('diamonds',  ['packet_no','pcs','weight','bag_id'], []));
app.use('/api/repairing', crud('repairing', ['bag_id','emp_id','issue','return','date'], ['bag_id']));
app.use('/api/filling',   crud('filling',   ['date','issue','return','emp_id','bag_id'], ['bag_id']));
app.use('/api/polishing', crud('polishing', ['date','issue','return','is_ppol','bag_id','emp_id'], ['bag_id']));
app.use('/api/setting',   crud('setting',   ['bag_id','emp_id','issue','return','loss','date'], ['bag_id']));

// ── Health check ──────────────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: '💎 Jewellery Workshop API running',
    routes: [
      '/api/emp', '/api/client', '/api/products',
      '/api/bags', '/api/diamonds',
      '/api/repairing', '/api/filling', '/api/polishing', '/api/setting',
    ],
  });
});

app.use((req, res) => res.status(404).json({ success: false, message: 'Route not found' }));
app.use((err, req, res, next) => res.status(500).json({ success: false, message: err.message }));

app.listen(PORT, () => console.log(`🚀 Server → http://localhost:${PORT}`));
