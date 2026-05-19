// helpers/crudFactory.js
const db = require('../config/db');

/**
 * Creates a full CRUD Express router for a given table.
 * @param {string} table  - MySQL table name
 * @param {string[]} fields - writable column names (NOT id / created_at)
 * @param {string[]} required - subset of fields that must be non-empty
 * @param {string} [joinSql] - optional JOIN clause appended to SELECT *
 */
function crudRouter(table, fields, required = [], joinSql = '') {
  const express = require('express');
  const router = express.Router();

  const selectSql = joinSql
    ? `SELECT ${table}.*, ${joinSql.selectCols} FROM ${table} ${joinSql.join}`
    : `SELECT * FROM \`${table}\``;

  // ── GET ALL ──────────────────────────────────────────────────────────────────
  router.get('/', async (req, res) => {
    try {
      const [rows] = await db.query(`${selectSql} ORDER BY \`${table}\`.id DESC`);
      res.json({ success: true, data: rows, count: rows.length });
    } catch (e) {
      res.status(500).json({ success: false, message: e.message });
    }
  });

  // ── GET ONE ──────────────────────────────────────────────────────────────────
  router.get('/:id', async (req, res) => {
    try {
      const [rows] = await db.query(`${selectSql} WHERE \`${table}\`.id = ?`, [req.params.id]);
      if (!rows.length) return res.status(404).json({ success: false, message: 'Not found' });
      res.json({ success: true, data: rows[0] });
    } catch (e) {
      res.status(500).json({ success: false, message: e.message });
    }
  });

  // ── CREATE ───────────────────────────────────────────────────────────────────
  router.post('/', async (req, res) => {
    for (const f of required) {
      if (!req.body[f] && req.body[f] !== 0) {
        return res.status(400).json({ success: false, message: `${f} is required` });
      }
    }
    const values = fields.map(f => req.body[f] ?? null);
    const cols   = fields.map(f => `\`${f}\``).join(', ');
    const ph     = fields.map(() => '?').join(', ');
    try {
      const [result] = await db.query(
        `INSERT INTO \`${table}\` (${cols}) VALUES (${ph})`, values
      );
      const [rows] = await db.query(`SELECT * FROM \`${table}\` WHERE id = ?`, [result.insertId]);
      res.status(201).json({ success: true, message: 'Created', data: rows[0] });
    } catch (e) {
      res.status(500).json({ success: false, message: e.message });
    }
  });

  // ── UPDATE ───────────────────────────────────────────────────────────────────
  router.put('/:id', async (req, res) => {
    for (const f of required) {
      if (!req.body[f] && req.body[f] !== 0) {
        return res.status(400).json({ success: false, message: `${f} is required` });
      }
    }
    const set    = fields.map(f => `\`${f}\` = ?`).join(', ');
    const values = [...fields.map(f => req.body[f] ?? null), req.params.id];
    try {
      const [check] = await db.query(`SELECT id FROM \`${table}\` WHERE id = ?`, [req.params.id]);
      if (!check.length) return res.status(404).json({ success: false, message: 'Not found' });
      await db.query(`UPDATE \`${table}\` SET ${set} WHERE id = ?`, values);
      const [rows] = await db.query(`SELECT * FROM \`${table}\` WHERE id = ?`, [req.params.id]);
      res.json({ success: true, message: 'Updated', data: rows[0] });
    } catch (e) {
      res.status(500).json({ success: false, message: e.message });
    }
  });

  // ── DELETE ───────────────────────────────────────────────────────────────────
  router.delete('/:id', async (req, res) => {
    try {
      const [check] = await db.query(`SELECT id FROM \`${table}\` WHERE id = ?`, [req.params.id]);
      if (!check.length) return res.status(404).json({ success: false, message: 'Not found' });
      await db.query(`DELETE FROM \`${table}\` WHERE id = ?`, [req.params.id]);
      res.json({ success: true, message: 'Deleted' });
    } catch (e) {
      res.status(500).json({ success: false, message: e.message });
    }
  });

  return router;
}

module.exports = crudRouter;
