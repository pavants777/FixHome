const express = require('express')
const routes =  express.Router();
const pool = require('../../config/connectDB');

routes.get('/getUser', async (req,res)=>{
    const {id} = req.query;

    try {
        const [rows] = await pool.query(
            'SELECT id,name,phone FROM users WHERE id = ?', 
            [id]
        );

        if (rows.length === 0) return res.status(400).json({ error: 'User not found' });
         const user = rows[0];

         res.status(200).json({ 
            user
        });
        
    } catch (error) {
        res.status(500).json({ error : `${error}`});
    }
});

module.exports = routes;



