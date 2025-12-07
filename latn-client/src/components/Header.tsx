import {
  AppBar,
  Toolbar,
  Box,
  IconButton,
  Typography,
  Button,
  Menu,
  MenuItem,
  Tooltip,
  Badge,
  Drawer,
  Divider,
  Popper,
} from "@mui/material";

import MenuIcon from "@mui/icons-material/Menu";
import CloseIcon from "@mui/icons-material/Close";
import ShoppingBagOutlined from "@mui/icons-material/ShoppingBagOutlined";
import AccountCircleOutlined from "@mui/icons-material/AccountCircleOutlined";
import FavoriteBorderIcon from "@mui/icons-material/FavoriteBorder";

import { useNavigate, useLocation } from "react-router-dom";
import { useState, useEffect } from "react";

import { useAuth } from "../contexts/AuthContext";
import SearchBar from "./SearchBar";
import ProductMegaMenu from "./ProductMegaMenu";
import api from "../api/axios";

export default function Header() {
  const nav = useNavigate();
  const loc = useLocation();
  const { user, logout } = useAuth();

  const isActive = (path: string) => loc.pathname === path;

  // USER MENU
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const handleMenu = (event: React.MouseEvent<HTMLElement>) =>
    setAnchorEl(event.currentTarget);
  const handleClose = () => setAnchorEl(null);

  const handleLogout = () => {
    logout();
    window.dispatchEvent(new Event("latn:cartChanged"));
    window.dispatchEvent(new Event("latn:wishlistChanged"));
    setTimeout(() => window.location.reload(), 50);
  };

  // WISHLIST + CART COUNTS
  const [wishlistCount, setWishlistCount] = useState(0);
  const [cartCount, setCartCount] = useState(0);

  useEffect(() => {
    const loadWishlist = () => {
      if (!user) return setWishlistCount(0);
      api
        .get("/wishlist", { params: { userId: user.id } })
        .then((res) => setWishlistCount(res.data.length || 0))
        .catch(() => setWishlistCount(0));
    };
    loadWishlist();
    const handler = () => loadWishlist();
    window.addEventListener("latn:wishlistChanged", handler);
    return () => window.removeEventListener("latn:wishlistChanged", handler);
  }, [user]);

  useEffect(() => {
    const loadCart = () => {
      api
        .get("/cart")
        .then((res) => setCartCount(res.data.items?.length || 0))
        .catch(() => setCartCount(0));
    };
    loadCart();
    const handler = () => loadCart();
    window.addEventListener("latn:cartChanged", handler);
    return () => window.removeEventListener("latn:cartChanged", handler);
  }, [user]);

  // MOBILE DRAWER
  const [drawerOpen, setDrawerOpen] = useState(false);

  const navItems = [
    { label: "Sản phẩm", path: "/products" },
    { label: "Hàng mới", path: "/new-products" },
    { label: "Sale", path: "/sale" },
    { label: "Về chúng tôi", path: "/about" },
    { label: "Liên hệ", path: "/contact" },
  ];

  // PC MEGA MENU (POPPER)
  const [anchorElMenu, setAnchorElMenu] = useState<null | HTMLElement>(null);
  let closeTimeout: NodeJS.Timeout | null = null;

  const handleOpenMenu = (event: React.MouseEvent<HTMLElement>) => {
    if (closeTimeout) clearTimeout(closeTimeout);
    setAnchorElMenu(event.currentTarget);
  };

  const handleCloseMenu = () => {
    closeTimeout = setTimeout(() => setAnchorElMenu(null), 200);
  };

  return (
    <>
      <AppBar
        position="sticky"
        elevation={4}
        sx={{
          bgcolor: "#1C1C1C",
          color: "#FFD700",
          borderBottom: "1px solid rgba(255, 215, 0, 0.25)",
        }}
      >
        <Toolbar
          disableGutters
          sx={{
            width: "100%",
            maxWidth: "1500px",
            mx: "auto",
            px: { xs: 1.5, md: 3 },
            py: 1,
            display: "flex",
            alignItems: "center",
            justifyContent: "space-between",
          }}
        >
          {/* LEFT BUTTON + LOGO */}
          <Box sx={{ display: "flex", alignItems: "center", gap: 1.5 }}>
            <Box sx={{ display: { xs: "block", md: "none" } }}>
              <IconButton
                onClick={() => setDrawerOpen(true)}
                sx={{ color: "#FFD700" }}
              >
                <MenuIcon fontSize="large" />
              </IconButton>
            </Box>

            <Typography
              onClick={() => nav("/")}
              sx={{
                fontWeight: 900,
                fontSize: 22,
                cursor: "pointer",
                color: "#FFD700",
              }}
            >
              LATN
            </Typography>

            {/* NAV PC */}
            <Box
              sx={{
                display: { xs: "none", md: "flex" },
                alignItems: "center",
                gap: 3,
                ml: 3,
              }}
            >
              {navItems.map((item) =>
                item.label === "Sản phẩm" ? (
                  <Typography
                    key={item.path}
                    onClick={() => nav(item.path)}
                    onMouseEnter={handleOpenMenu}
                    onMouseLeave={handleCloseMenu}
                    sx={{
                      fontWeight: isActive(item.path) ? 700 : 600,
                      fontSize: 16,
                      cursor: "pointer",
                      color: "#FFD700",
                      position: "relative",
                      "&:after": {
                        content: '""',
                        position: "absolute",
                        bottom: -4,
                        height: "2px",
                        left: 0,
                        width: isActive(item.path) ? "100%" : "0%",
                        transition: "width 0.25s ease",
                        backgroundColor: "#FFD700",
                      },
                      "&:hover::after": { width: "100%" },
                    }}
                  >
                    {item.label}
                  </Typography>
                ) : (
                  <Typography
                    key={item.path}
                    onClick={() => nav(item.path)}
                    sx={{
                      fontWeight: isActive(item.path) ? 700 : 600,
                      fontSize: 16,
                      cursor: "pointer",
                      color: "#FFD700",
                      position: "relative",
                      "&:after": {
                        content: '""',
                        position: "absolute",
                        bottom: -4,
                        height: "2px",
                        left: 0,
                        width: isActive(item.path) ? "100%" : "0%",
                        transition: "width 0.25s ease",
                        backgroundColor: "#FFD700",
                      },
                      "&:hover::after": { width: "100%" },
                    }}
                  >
                    {item.label}
                  </Typography>
                )
              )}
            </Box>
          </Box>

          {/* SEARCH PC */}
          <Box
            sx={{
              flexGrow: 1,
              maxWidth: 600,
              mx: "auto",
              display: { xs: "none", md: "block" },
            }}
          >
            <SearchBar />
          </Box>

          {/* RIGHT: USER + WISHLIST + CART */}
          <Box sx={{ display: "flex", alignItems: "center", gap: 1.5 }}>
            {user ? (
              <>
                <Button
                  variant="text"
                  onClick={handleMenu}
                  startIcon={<AccountCircleOutlined sx={{ color: "#FFD700" }} />}
                  sx={{ color: "#FFD700", display: { xs: "none", md: "inline-flex" } }}
                >
                  Xin chào, {user.name || "Khách"}
                </Button>

                <Menu anchorEl={anchorEl} open={Boolean(anchorEl)} onClose={handleClose}>
                  <MenuItem
                    onClick={() => {
                      handleClose();
                      nav("/profile");
                    }}
                  >
                    Hồ sơ cá nhân
                  </MenuItem>
                  <MenuItem onClick={handleLogout}>Đăng xuất</MenuItem>
                </Menu>
              </>
            ) : (
              <Button
                variant="text"
                onClick={() => nav("/login")}
                startIcon={<AccountCircleOutlined sx={{ color: "#FFD700" }} />}
                sx={{ color: "#FFD700", display: { xs: "none", md: "inline-flex" } }}
              >
                Đăng nhập
              </Button>
            )}

            <Tooltip title="Danh sách yêu thích">
              <IconButton
                sx={{ color: "#FFD700" }}
                onClick={() => nav(user ? "/wishlist" : "/login")}
              >
                <Badge badgeContent={wishlistCount} color="error">
                  <FavoriteBorderIcon />
                </Badge>
              </IconButton>
            </Tooltip>

            <IconButton sx={{ color: "#FFD700" }} onClick={() => nav("/cart")}>
              <Badge badgeContent={cartCount} color="error">
                <ShoppingBagOutlined />
              </Badge>
            </IconButton>
          </Box>
        </Toolbar>

        {/* SEARCH MOBILE */}
        <Box sx={{ display: { xs: "block", md: "none" }, px: 2, pb: 1.5 }}>
          <SearchBar />
        </Box>
      </AppBar>

      {/* ================= PC POPPER ================= */}
      <Popper
        open={Boolean(anchorElMenu)}
        anchorEl={anchorElMenu}
        placement="bottom-start"
        modifiers={[{ name: "offset", options: { offset: [0, 10] } }]}
        sx={{ zIndex: 2000, display: { xs: "none", md: "block" } }}
      >
        <Box
          onMouseEnter={() => closeTimeout && clearTimeout(closeTimeout)}
          onMouseLeave={() => setAnchorElMenu(null)}
          sx={{
            mt: 1,
            borderRadius: 2,
            boxShadow: "0 8px 25px rgba(0,0,0,0.25)",
            backgroundColor: "#fff",
          }}
        >
          <ProductMegaMenu />
        </Box>
      </Popper>

      {/* ================= MOBILE DRAWER ================= */}
      <Drawer anchor="left" open={drawerOpen} onClose={() => setDrawerOpen(false)}>
        <Box sx={{ width: 280, p: 2 }}>
          <Box sx={{ display: "flex", justifyContent: "space-between" }}>
            <Typography sx={{ fontWeight: 700, fontSize: 20 }}>Menu</Typography>
            <IconButton onClick={() => setDrawerOpen(false)}>
              <CloseIcon />
            </IconButton>
          </Box>

          <Divider sx={{ my: 2 }} />

          {navItems.map((item) => (
            <Typography
              key={item.path}
              onClick={() => {
                nav(item.path);
                setDrawerOpen(false);
              }}
              sx={{
                fontSize: 17,
                py: 1.3,
                cursor: "pointer",
                "&:hover": { color: "#FFC107" },
              }}
            >
              {item.label}
            </Typography>
          ))}

          <Divider sx={{ my: 2 }} />

          <Typography sx={{ fontWeight: 700, mb: 1.5 }}>
            Danh mục sản phẩm
          </Typography>

          <ProductMegaMenu mobile closeDrawer={() => setDrawerOpen(false)} />
        </Box>
      </Drawer>
    </>
  );
}
