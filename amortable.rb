# amortable - Loan payment calculator and amortization schedule printer
# Version: 0.1.1
# Made by: francisco@tolesco.com
# Date: 2026/05/16
#
# The MIT License
# Copyright (c) 2015-2026 Jesús Francisco Rodríguez Pérez (tolesco)
#
# Permission is hereby granted, free of charge, to any person obtaining
# a copy of this software and associated documentation files (the
# "Software"), to deal in the Software without restriction, including
# without limitation the rights to use, copy, modify, merge, publish,
# distribute, sublicense, and/or sell copies of the Software, and to
# permit persons to whom the Software is furnished to do so, subject to
# the following conditions:
#
# The above copyright notice and this permission notice shall be
# included in all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
# EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
# MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
# NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE
# LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION
# OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION
# WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

# ─────────────────────────────────────────────
#  Value Objects
# ─────────────────────────────────────────────

PaymentType = Struct.new(:code, :name, :yearly_frequency)

PAYMENT_TYPES = {
  1 => PaymentType.new(1, "Monthly",   12),
  2 => PaymentType.new(2, "Biweekly",  26),
  3 => PaymentType.new(3, "Weekly",    52)
}.freeze

AmortizationRow = Struct.new(:period, :payment, :principal, :interest, :balance)

# ─────────────────────────────────────────────
#  Loan (data object)
# ─────────────────────────────────────────────

Loan = Struct.new(:principal, :annual_rate, :periods, :payment_type) do
  def periodic_rate
    annual_rate / payment_type.yearly_frequency
  end
end

# ─────────────────────────────────────────────
#  LoanCalculator (service)
# ─────────────────────────────────────────────

module LoanCalculator
  def self.fixed_payment(loan)
    r = loan.periodic_rate
    n = loan.periods
    (loan.principal * (r / (1 - (1 + r)**(-n)))).round(2)
  end

  def self.total_payment(loan)
    (fixed_payment(loan) * loan.periods).round(2)
  end

  def self.total_interest(loan)
    (total_payment(loan) - loan.principal).round(2)
  end

  def self.amortization_schedule(loan)
    payment   = fixed_payment(loan)
    balance   = loan.principal
    rows      = []

    loan.periods.times do |i|
      period   = i + 1
      interest = (balance * loan.periodic_rate).round(2)
      principal_paid = (payment - interest).round(2)

      # Last period: absorb rounding dust so balance lands exactly at 0
      balance = if period == loan.periods
                  0.0
                else
                  (balance - principal_paid).round(2)
                end

      rows << AmortizationRow.new(period, payment, principal_paid, interest, balance)
    end

    rows
  end
end

# ─────────────────────────────────────────────
#  TUI (display service)
# ─────────────────────────────────────────────

module TUI
  # Box-drawing chars
  H  = "─"
  V  = "│"
  TL = "┌"; TR = "┐"; BL = "└"; BR = "┘"
  ML = "├"; MR = "┤"; TM = "┬"; BM = "┴"; XX = "┼"

  # ANSI
  RESET  = "\e[0m"
  BOLD   = "\e[1m"
  DIM    = "\e[2m"
  CYAN   = "\e[36m"
  GREEN  = "\e[32m"
  YELLOW = "\e[33m"

  # Column widths  [period, payment, principal, interest, balance]
  COL_W = [8, 12, 12, 12, 14].freeze
  TOTAL_W = COL_W.sum + COL_W.size + 1  # inner separators + outer walls

  # ── helpers ───────────────────────────────

  def self.currency(amount)
    "$#{"%.2f" % amount}"
  end

  def self.hr_top
    TL + COL_W.map { |w| H * w }.join(TM) + TR
  end

  def self.hr_mid
    ML + COL_W.map { |w| H * w }.join(XX) + MR
  end

  def self.hr_bot
    BL + COL_W.map { |w| H * w }.join(BM) + BR
  end

  def self.row(*cells)
    padded = cells.each_with_index.map do |cell, i|
      cell.to_s.rjust(COL_W[i] - 1).ljust(COL_W[i])
    end
    V + padded.join(V) + V
  end

  def self.banner(text, width: TOTAL_W)
    pad = [(width - text.length - 2) / 2, 0].max
    "#{BOLD}#{CYAN}" + TL + H * (width - 2) + TR + RESET + "\n" +
    "#{BOLD}#{CYAN}" + V  + " " * pad + text + " " * (width - 2 - pad - text.length) + V + RESET + "\n" +
    "#{BOLD}#{CYAN}" + BL + H * (width - 2) + BR + RESET
  end

  def self.section(title)
    "#{BOLD}#{YELLOW}  #{title}#{RESET}"
  end

  def self.kv(label, value, color: GREEN)
    "  #{DIM}#{label.ljust(34)}#{RESET}#{BOLD}#{color}#{value}#{RESET}"
  end

  def self.thin_rule(width: TOTAL_W)
    "  #{DIM}#{H * (width - 4)}#{RESET}"
  end

  # ── main print methods ─────────────────────

  def self.print_loan_info(loan)
    payment       = LoanCalculator.fixed_payment(loan)
    total_pay     = LoanCalculator.total_payment(loan)
    total_interest = LoanCalculator.total_interest(loan)

    puts ""
    puts banner("  AMORTABLE  —  Loan Calculator  ")
    puts ""
    puts section("LOAN INFORMATION")
    puts thin_rule
    puts kv("Principal:",                currency(loan.principal))
    puts kv("Annual interest rate:",     "#{"%.4f" % (loan.annual_rate * 100)}%")
    puts kv("Payment type:",             loan.payment_type.name)
    puts kv("Number of periods:",        "#{loan.periods} #{loan.payment_type.name.downcase} payments")
    puts thin_rule
    puts kv("Payment per period:",       currency(payment))
    puts kv("Total to pay:",             currency(total_pay))
    puts kv("Total interest:",           currency(total_interest), color: YELLOW)
    puts ""
  end

  def self.print_schedule(rows)
    puts section("AMORTIZATION SCHEDULE")
    puts ""
    puts "  " + hr_top
    puts "  " + row(
      "Period", "Payment", "Principal", "Interest", "Balance"
    ).gsub(/^./, "#{BOLD}#{CYAN}│#{RESET}").tap { |r|
      r.gsub!(/(?<=.)│(?=.)/) { "#{CYAN}│#{RESET}" }
    }
    puts "  " + hr_mid

    rows.each_with_index do |r, idx|
      color = idx.even? ? "" : DIM
      line  = "  " + row(
        r.period,
        currency(r.payment),
        currency(r.principal),
        currency(r.interest),
        currency(r.balance)
      )
      puts "#{color}#{line}#{RESET}"
    end

    puts "  " + hr_bot
    puts ""
  end
end

# ─────────────────────────────────────────────
#  Input helper
# ─────────────────────────────────────────────

module Prompt
  def self.ask(label, color: TUI::CYAN)
    print "  #{TUI::BOLD}#{color}#{label}#{TUI::RESET} "
    gets.chomp
  end

  def self.section(title)
    puts TUI.section(title)
    puts TUI.thin_rule
  end
end

# ─────────────────────────────────────────────
#  Main
# ─────────────────────────────────────────────

if __FILE__ == $0
  puts ""
  Prompt.section("LOAN PARAMETERS")
  puts ""

  annual_rate  = Prompt.ask("Annual interest rate % (e.g. 25):").to_f / 100
  principal    = Prompt.ask("Principal amount:").to_f
  periods      = Prompt.ask("Number of periods:").to_i

  puts ""
  puts "  #{TUI::BOLD}Payment type:#{TUI::RESET}"
  PAYMENT_TYPES.each { |k, pt| puts "    #{TUI::DIM}#{k})#{TUI::RESET} #{pt.name}" }
  payment_type_code = Prompt.ask("Select (1/2/3):").to_i

  payment_type = PAYMENT_TYPES.fetch(payment_type_code, PAYMENT_TYPES[1])
  loan         = Loan.new(principal, annual_rate, periods, payment_type)
  schedule     = LoanCalculator.amortization_schedule(loan)

  TUI.print_loan_info(loan)
  TUI.print_schedule(schedule)
end
