const socketIo = require('socket.io');
const pool = require('../../config/connectDB');
const { sendNotification } = require('../../config/connectFB');

function calculateDistance(lat1, lon1, lat2, lon2) {
    const R = 6371; // km
    const dLat = (lat2 - lat1) * Math.PI / 180;
    const dLon = (lon2 - lon1) * Math.PI / 180;
    const a =
        Math.sin(dLat / 2) * Math.sin(dLat / 2) +
        Math.cos(lat1 * Math.PI / 180) *
        Math.cos(lat2 * Math.PI / 180) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
}

function initSocket(server) {
    console.log('🧩 Initializing Socket.IO...');

    const io = socketIo(server, {
        cors: {
            origin: '*',
            methods: ['GET', 'POST'],
        },
    });

    io.on('connection', (socket) => {
        console.log(`✅ Client connected: ${socket.id}`);

        // Register Business
        socket.on('register-business', async (rawData) => {
            console.log("📦 RAW register-business payload:", rawData);

            let data = rawData;
            if (typeof rawData === "string") {
                try {
                    const cleaned = rawData.replace(/,\s*}/g, "}").replace(/,\s*]/g, "]");
                    data = JSON.parse(cleaned);
                } catch (err) {
                    console.error("❌ Invalid JSON payload:", rawData);
                    return;
                }
            }

            const { id, latitude, longitude } = data || {};
            const safeId = parseInt(id, 10);

            if (isNaN(safeId)) {
                console.error("❌ Invalid business ID:", id);
                return;
            }

            const safeLatitude = (typeof latitude === "number" ? latitude : null);
            const safeLongitude = (typeof longitude === "number" ? longitude : null);

            try {
                await pool.execute(
                    `
                    UPDATE businessUser
                    SET socketId = ?, latitude = ?, longitude = ?, isAvailable = TRUE
                    WHERE id = ?
                    `,
                    [socket.id, safeLatitude, safeLongitude, safeId]
                );
                const [businessRows] = await pool.query(
                    'SELECT * FROM businessUser WHERE id = ? LIMIT 1',
                    [safeId]
                );

                if (businessRows.length === 0) {
                    console.error("❌ Business not found after update.");
                    return;
                }

                const business = businessRows[0];
                console.log(business.fcm_token);
                if (business.fcm_token) {
                    sendNotification(
                        business.fcm_token,
                        "Your Business Is Live Now ",
                        "You're ready to receive service requests!"
                    );
                }

                if (safeLatitude !== null && safeLongitude !== null) {
                    const [requests] = await pool.query(
                        `
                        SELECT 
                            id, user_id, latitude, longitude, service_type, description,
                            (6371 * ACOS(
                                COS(RADIANS(?)) * COS(RADIANS(latitude)) *
                                COS(RADIANS(longitude) - RADIANS(?)) +
                                SIN(RADIANS(?)) * SIN(RADIANS(latitude))
                            )) AS distance
                        FROM received_requests
                        WHERE service_type = ?
                        AND (is_accepted = FALSE OR (is_accepted = TRUE AND accepted_user_id = ?))
                        HAVING distance <= 5
                        ORDER BY requested_at DESC
                        `,
                        [safeLatitude, safeLongitude, safeLatitude, business.serviceType, safeId]
                    );
                    socket.emit('nearby-requests', requests);
                }
            } catch (error) {
                console.error('❌ Error registering business:', error.message);
            }
        });

        // Get Near Business
        socket.on('get-near-business', async (rawData) => {
            console.log('Function called');
            let data = rawData;

            if (typeof rawData === "string") {
                try {
                    const cleaned = rawData.replace(/,\s*}/g, "}").replace(/,\s*]/g, "]");
                    data = JSON.parse(cleaned);
                } catch (err) {
                    console.error("❌ Invalid JSON payload:", rawData);
                    return;
                }
            }

            const { id } = data || {};
            const safeId = parseInt(id, 10);

            if (isNaN(safeId)) {
                return;
            }

            try {
                await pool.execute(
                    `
                    UPDATE businessUser
                    SET socketId = ?
                    WHERE id = ?
                    `,
                    [socket.id, safeId]
                );

                const [businessRows] = await pool.query(
                    'SELECT * FROM businessUser WHERE id = ? LIMIT 1',
                    [safeId]
                );

                if (businessRows.length === 0) {
                    return;
                }

                const business = businessRows[0];
                const [requests] = await pool.query(
                    `
                    SELECT 
                        id, user_id, latitude, longitude, service_type, description,address,requested_at,
                        (6371 * ACOS(
                            COS(RADIANS(?)) * COS(RADIANS(latitude)) *
                            COS(RADIANS(longitude) - RADIANS(?)) +
                            SIN(RADIANS(?)) * SIN(RADIANS(latitude))
                        )) AS distance
                    FROM received_requests
                    WHERE service_type = ?
                    AND (is_accepted = FALSE OR (is_accepted = TRUE AND accepted_user_id = ?))
                    HAVING distance <= 5
                    ORDER BY requested_at DESC
                    `,
                    [business.latitude, business.longitude, business.latitude, business.serviceType, safeId]
                );
                socket.emit('nearby-requests', requests);
            } catch (error) {
                console.error('❌ Error fetching near business:', error.message);
            }
        });

        // Unregister Business
        socket.on('unregister-business', async (rawData) => {
            console.log("📦 RAW unregister-business payload:", rawData);

            let data = rawData;
            if (typeof rawData === "string") {
                try {
                    const cleaned = rawData.replace(/,\s*}/g, "}").replace(/,\s*]/g, "]");
                    data = JSON.parse(cleaned);
                } catch (err) {
                    console.error("❌ Invalid JSON payload:", rawData);
                    return;
                }
            }

            const { id } = data || {};
            const safeId = parseInt(id, 10);

            if (isNaN(safeId)) {
                console.error("❌ Invalid business ID:", id);
                return;
            }

            try {
                await pool.execute(
                    `
                    UPDATE businessUser
                    SET socketId = NULL, isAvailable = FALSE
                    WHERE id = ?
                    `,
                    [safeId]
                );

                const [businessRows] = await pool.query(
                    'SELECT * FROM businessUser WHERE id = ? LIMIT 1',
                    [safeId]
                );

                if (businessRows.length === 0) {
                    console.error("❌ Business not found after unregister.");
                    return;
                }

                const business = businessRows[0];

                if (business.fcm_token) {
                    sendNotification(
                        business.fcm_token,
                        "You're now Offline",
                        "You won’t receive service requests until you go live again."
                    );
                }

                socket.emit("business-unregistered", { success: true });
            } catch (error) {
                socket.emit("business-unregistered", { success: false });
            }
        });

        // On Request Accept
        socket.on('on-accept', async (rawData) => {
            let data = rawData;

            if (typeof rawData === "string") {
                try {
                    const cleaned = rawData.replace(/,\s*}/g, "}").replace(/,\s*]/g, "]");
                    data = JSON.parse(cleaned);
                } catch (err) {
                    console.error("❌ Failed to parse user request:", err.message);
                    return;
                }
            }

            const { requestId, businessUserId } = data;

            const [businessRows] = await pool.query(
                'SELECT * FROM businessUser WHERE id = ? LIMIT 1',
                [businessUserId]
            );

            if (businessRows.length === 0) {
                return socket.emit('error', { message: 'Business not found' });
            }

            const business = businessRows[0];

            const [requestData] = await pool.execute(
                `UPDATE received_requests 
                 SET is_accepted = ?, accepted_user_id = ?, accepted_at = NOW()
                 WHERE id = ?`,
                [1, businessUserId, requestId]
            );

            if (requestData.affectedRows === 0) {
                return socket.emit('error', { message: 'Request not found or already accepted' });
            }

            io.emit('request-accepted', { success: true, requestId });

            // Find all other businesses within 5 km
            const [nearbyBusinesses] = await pool.query(
                `
                SELECT id, socketId, latitude, longitude
                FROM businessUser
                WHERE isAvailable = TRUE
                  AND id != ?
                `,
                [businessUserId]
            );

            for (let otherBusiness of nearbyBusinesses) {
                if (!otherBusiness.latitude || !otherBusiness.longitude || !business.latitude || !business.longitude) {
                    continue;
                }

                const dist = calculateDistance(
                    business.latitude, business.longitude,
                    otherBusiness.latitude, otherBusiness.longitude
                );

                if (dist <= 5 && otherBusiness.socketId) {
                    io.to(otherBusiness.socketId).emit('remove-request', { requestId });
                }
            }

            console.log('✅ End - function');
        });

        // User Service Request
        socket.on('user-request', async (rawData) => {
            let data = rawData;

            if (typeof rawData === "string") {
                try {
                    const cleaned = rawData.replace(/,\s*}/g, "}").replace(/,\s*]/g, "]");
                    data = JSON.parse(cleaned);
                } catch (err) {
                    console.error("❌ Failed to parse user request:", err.message);
                    return;
                }
            }

            const { userId, latitude, longitude, serviceType, description, address } = data || {};
            const lat = Number(latitude);
            const lon = Number(longitude);

            if (isNaN(lat) || isNaN(lon)) {
                console.error("❌ Invalid user request location.");
                return;
            }

            try {
                const [result] = await pool.execute(
                    'INSERT INTO received_requests (user_id, latitude, longitude, service_type, description, address, requested_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
                    [userId, latitude, longitude, serviceType, description, address, new Date()]
                );

                const requestId = result.insertId;

                const [requestData] = await pool.query('SELECT * FROM received_requests WHERE id = ?', [requestId]);

                const [rows] = await pool.query('SELECT * FROM users WHERE id = ?', [userId]);
                if (rows.length > 0 && rows[0].fcm_token) {
                    sendNotification(
                        rows[0].fcm_token,
                        "FixHome Request Received",
                        `Your request for ${serviceType} has been received successfully!`
                    );
                }

                const [businesses] = await pool.query(
                    `
                    SELECT 
                        id, name, socketId, serviceType, fcm_token,
                        (6371 * ACOS(
                            COS(RADIANS(?)) * COS(RADIANS(latitude)) *
                            COS(RADIANS(longitude) - RADIANS(?)) +
                            SIN(RADIANS(?)) * SIN(RADIANS(latitude))
                        )) AS distance
                    FROM businessUser
                    WHERE isAvailable = TRUE
                        AND serviceType = ?
                    HAVING distance <= 5
                    ORDER BY distance ASC
                    `,
                    [latitude, longitude, latitude, serviceType]
                );

                console.log(`📍 ${businesses.length} nearby businesses found`);

                businesses.forEach((business) => {
                    if (business.socketId) {
                        io.to(business.socketId).emit("new-service-request", {
                            requestId,
                            userId,
                            latitude,
                            longitude,
                            serviceType,
                            description,
                        });
                        console.log(`📨 Sent real-time request to business ${business.id}`);
                    }

                    if (business.fcm_token) {
                        sendNotification(
                            business.fcm_token,
                            "New Service Request",
                            `You have a new ${serviceType} request near you.`
                        );
                        console.log(`🔔 Push notification sent to ${business.name || business.id}`);
                    }
                    socket.emit('request-sent', requestData[0]);
                });

            } catch (err) {
                console.error("❌ Error processing user request:", err.message);
            }
        });

        // Disconnect
        socket.on('disconnect', () => {
            console.log(`❌ Client disconnected: ${socket.id}`);
        });
    });
}

module.exports = { initSocket };
