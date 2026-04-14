import { useEffect } from "react";
import { useLocation } from "wouter";

export default function ScrollToTop() {
  const [pathname] = useLocation();

  useEffect(() => {
    // Reseta o scroll para o topo em qualquer mudança de rota
    window.scrollTo(0, 0);
  }, [pathname]);

  return null;
}
