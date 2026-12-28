

"use client";

import Link from "next/link";
import { useState } from "react";
import { Menu, X } from "lucide-react";

const navLinks = [
  { name: "Home", href: "#home" },
  { name: "About", href: "#about" },
  { name: "Skills", href: "#skills" },
  { name: "Projects", href: "#projects" },
  { name: "Contact", href: "#contact" },
];

export default function Navbar() {
  const [isOpen, setIsOpen] = useState(false);

  return (
    <header className="sticky top-0 z-50 border-b border-border bg-white/95 backdrop-blur">
      <nav className="container-page flex items-center justify-between py-4">
        <Link
          href="/"
          className="text-2xl font-bold tracking-tight text-ink-900"
          onClick={() => setIsOpen(false)}
        >
          Sarah<span className="text-brand-600">.</span>
        </Link>

        {/* Desktop navigation */}
        <div className="hidden items-center gap-8 md:flex">
          {navLinks.map((link) => (
            <Link
              key={link.name}
              href={link.href}
              className="text-sm font-medium text-ink-600 transition hover:text-brand-700"
            >
              {link.name}
            </Link>
          ))}
          <a
  href="/resume.pdf"
  download="Sarah-Khatun-Resume.pdf"
  className="inline-flex items-center gap-2 rounded-lg bg-brand-700 px-4 py-2.5 text-sm font-medium text-white transition hover:bg-brand-800"
>
  Download Resume
</a>
        </div>

        {/* Mobile menu button */}
        <button
          type="button"
          aria-label={isOpen ? "Close navigation menu" : "Open navigation menu"}
          aria-expanded={isOpen}
          onClick={() => setIsOpen(!isOpen)}
          className="rounded-lg p-2 text-ink-700 hover:bg-brand-50 md:hidden"
        >
          {isOpen ? <X size={24} /> : <Menu size={24} />}
        </button>
      </nav>

      {/* Mobile navigation */}
      {isOpen && (
        <div className="border-t border-border bg-white py-4 md:hidden">
          <div className="container-page flex flex-col gap-4">
            {navLinks.map((link) => (
              <Link
                key={link.name}
                href={link.href}
                onClick={() => setIsOpen(false)}
                className="text-sm font-medium text-ink-600 transition hover:text-brand-700"
              >
                {link.name}
              </Link>
            ))}
            <a
              href="/resume.pdf"
              download="Sarah-Khatun-Resume.pdf"
              className="inline-flex items-center gap-2 rounded-lg bg-brand-700 px-4 py-2.5 text-sm font-medium text-white transition hover:bg-brand-800"
            >
              Download Resume
            </a>
          </div>
        </div>
      )}
    </header>
  );
}
