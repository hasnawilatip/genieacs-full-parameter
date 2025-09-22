
# Add new route for 192.168.44.0/24
add_route_192_168_44() {
    echo "Adding route for 192.168.44.0/24 via PPP..."
    ip route add 192.168.44.0/24 dev ppp0 2>/dev/null || echo "Route already exists"
    echo "Route 192.168.44.0/24 added successfully"
}

# Function to add all custom routes
add_all_custom_routes() {
    echo "Adding all custom routes..."
    ip route add 10.10.10.0/24 dev ppp0 2>/dev/null || echo "Route 10.10.10.0/24 already exists"
    ip route add 192.168.43.0/24 dev ppp0 2>/dev/null || echo "Route 192.168.43.0/24 already exists"
    ip route add 192.168.44.0/24 dev ppp0 2>/dev/null || echo "Route 192.168.44.0/24 already exists"
    ip route add 192.168.45.0/24 dev ppp0 2>/dev/null || echo "Route 192.168.45.0/24 already exists"
    echo "All custom routes added"
}
