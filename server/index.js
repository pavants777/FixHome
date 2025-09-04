const express = require('express');
const http = require('http');
require('dotenv').config();
const userRoutes = require('./routes/users/usersLogin');
const businessUser = require('./routes/businessUser/businessUser');
const { initSocket } = require('./routes/serviceRoutes/addServices'); 
const otpRoutes = require('./routes/users/otpVerification')
const businessOtpRoutes = require('./routes/businessUser/otpVerification')
const getUserForBusiness = require('./routes/businessUser/getUserForBusinessUser')

const app = express();
app.use(express.json());
app.use('/assets', express.static('public/assets'));
app.use('/fixhome', userRoutes);
app.use('/fixhomeBusiness', businessUser);
app.use('/fixhomeBusiness/otp',businessOtpRoutes);
app.use('/fixhomeBusiness/details', getUserForBusiness);
app.use('/fixhome/otp',otpRoutes);

app.get('/', (req,res)=>{
    res.json({"message" : "Hello World"});
})


const server = http.createServer(app);
initSocket(server);

// Start server
const PORT = process.env.PORT || 3000;

server.listen(PORT, "0.0.0.0", () => {
  console.log(`🚀 Server running on http://localhost:${PORT}`);
});
